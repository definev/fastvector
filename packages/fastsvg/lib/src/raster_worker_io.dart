import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Persistent multi-core background isolate pool for C11/NEON SVG rasterization.
///
/// Routes jobs by `sceneId % workerCount` so each worker retains parsed
/// [FastSvgScene]s, compiled `_FlatDrawPlan`s, and flattened polylines across
/// `currentColor` changes without re-sending scene graphs. Pixel buffers return
/// via [TransferableTypedData] with zero copy.
final class FastSvgRasterWorkerPool {
  FastSvgRasterWorkerPool({int? workerCount})
    : _targetWorkers =
          workerCount ??
          math.min(4, math.max(2, Platform.numberOfProcessors ~/ 2));

  final int _targetWorkers;
  final List<_WorkerSlot> _workers = <_WorkerSlot>[];
  final Map<int, Completer<Uint8List>> _inflight =
      <int, Completer<Uint8List>>{};
  final Map<int, (int sceneId, int workerIdx)> _jobMeta = <int, (int, int)>{};
  ReceivePort? _replyPort;
  Future<void>? _starting;
  Timer? _idleTimer;
  int _nextJobId = 1;
  int _epoch = 0;

  static bool _isWidgetTest() {
    if (kReleaseMode) return false;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
    } catch (_) {
      return false;
    }
  }

  bool get isSupported => !_isWidgetTest();

  Future<Uint8List>? submit({
    required int sceneId,
    required FastSvgScene scene,
    required int width,
    required int height,
    required int? currentColorArgb,
    Map<int, PixelVectorImage>? resolvedImages,
  }) {
    if (!isSupported) return null;
    final epoch = _epoch;
    final jobId = _nextJobId++;
    final completer = Completer<Uint8List>();
    _inflight[jobId] = completer;

    if (_workers.length == _targetWorkers) {
      _dispatch(
        jobId: jobId,
        sceneId: sceneId,
        scene: scene,
        width: width,
        height: height,
        currentColorArgb: currentColorArgb,
        resolvedImages: resolvedImages,
      );
    } else {
      _ensureStarted(epoch).then(
        (_) {
          if (epoch != _epoch || !_inflight.containsKey(jobId)) return;
          _dispatch(
            jobId: jobId,
            sceneId: sceneId,
            scene: scene,
            width: width,
            height: height,
            currentColorArgb: currentColorArgb,
            resolvedImages: resolvedImages,
          );
        },
        onError: (Object error, StackTrace stack) {
          if (epoch == _epoch) {
            _starting = null;
          }
          final c = _inflight.remove(jobId);
          if (c != null && !c.isCompleted) {
            c.completeError(error, stack);
          }
        },
      );
    }
    return completer.future;
  }

  Future<void> _ensureStarted(int epoch) {
    return _starting ??= _spawnWorkers(epoch);
  }

  Future<void> _spawnWorkers(int epoch) async {
    final replyPort = _replyPort ??= ReceivePort()..listen(_onWorkerMessage);
    final handshakes = <Future<_WorkerSlot>>[];
    for (var i = 0; i < _targetWorkers; i++) {
      handshakes.add(_spawnOne(replyPort.sendPort));
    }
    final List<_WorkerSlot> spawned;
    try {
      spawned = await Future.wait(handshakes);
    } catch (_) {
      if (epoch == _epoch) {
        _starting = null;
      }
      rethrow;
    }
    if (epoch != _epoch) {
      for (final w in spawned) {
        w.isolate.kill(priority: Isolate.immediate);
      }
      return;
    }
    _workers.addAll(spawned);
  }

  Future<_WorkerSlot> _spawnOne(SendPort replyPort) async {
    final ready = ReceivePort();
    final isolate = await Isolate.spawn<List<Object>>(_workerEntry, <Object>[
      ready.sendPort,
      replyPort,
    ], debugName: 'fastsvg_raster_worker');
    final cmdPort = await ready.first as SendPort;
    ready.close();
    return _WorkerSlot(isolate: isolate, sendPort: cmdPort);
  }

  void _dispatch({
    required int jobId,
    required int sceneId,
    required FastSvgScene scene,
    required int width,
    required int height,
    required int? currentColorArgb,
    Map<int, PixelVectorImage>? resolvedImages,
  }) {
    final workerIdx = sceneId % _workers.length;
    final slot = _workers[workerIdx];
    final needsScene = slot.knownSceneIds.add(sceneId);
    if (!needsScene && slot.knownSceneIds.length > 1) {
      slot.knownSceneIds.remove(sceneId);
      slot.knownSceneIds.add(sceneId);
    }
    if (slot.knownSceneIds.length > 160) {
      final oldest = slot.knownSceneIds.first;
      slot.knownSceneIds.remove(oldest);
    }
    _jobMeta[jobId] = (sceneId, workerIdx);
    try {
      slot.sendPort.send(<Object?>[
        jobId,
        sceneId,
        needsScene ? scene : null,
        width,
        height,
        currentColorArgb,
        resolvedImages,
      ]);
      _resetIdleTimer();
    } catch (e, st) {
      _jobMeta.remove(jobId);
      slot.knownSceneIds.remove(sceneId);
      final c = _inflight.remove(jobId);
      if (c != null && !c.isCompleted) {
        c.completeError(e, st);
      }
    }
  }

  void _onWorkerMessage(dynamic message) {
    if (message is! List) return;
    final jobId = message[0] as int;
    final meta = _jobMeta.remove(jobId);
    final completer = _inflight.remove(jobId);
    if (completer == null || completer.isCompleted) return;
    final payload = message[1];
    if (payload is TransferableTypedData) {
      completer.complete(payload.materialize().asUint8List());
    } else {
      if (payload is String &&
          payload.startsWith('missing scene ') &&
          meta != null) {
        final (sceneId, workerIdx) = meta;
        if (workerIdx < _workers.length) {
          _workers[workerIdx].knownSceneIds.remove(sceneId);
        }
      }
      completer.completeError(
        StateError('FastSvg raster worker error: $payload'),
      );
    }
    _resetIdleTimer();
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (_inflight.isNotEmpty) return;
    _idleTimer = Timer(const Duration(seconds: 8), dispose);
  }

  void dispose() {
    _epoch++;
    _idleTimer?.cancel();
    _idleTimer = null;
    for (final w in _workers) {
      w.sendPort.send(null);
      w.isolate.kill(priority: Isolate.beforeNextEvent);
    }
    _workers.clear();
    _starting = null;
    _replyPort?.close();
    _replyPort = null;
    for (final c in _inflight.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('FastSvgRasterWorkerPool disposed'));
      }
    }
    _inflight.clear();
    _jobMeta.clear();
  }
}

final class _WorkerSlot {
  _WorkerSlot({required this.isolate, required this.sendPort});

  final Isolate isolate;
  final SendPort sendPort;
  final Set<int> knownSceneIds = <int>{};
}

void _workerEntry(List<Object> init) {
  final handshakePort = init[0] as SendPort;
  final replyPort = init[1] as SendPort;
  final inbox = ReceivePort();
  handshakePort.send(inbox.sendPort);

  final backend = SoftwareVectorBackend();
  NativePixelBuffer? scratchBuf;
  final scenes = <int, FastSvgScene>{};

  inbox.listen((dynamic message) {
    if (message == null) {
      scratchBuf?.dispose();
      backend.dispose();
      inbox.close();
      return;
    }
    final req = message as List<Object?>;
    final jobId = req[0]! as int;
    final sceneId = req[1]! as int;
    final incomingScene = req[2] as FastSvgScene?;
    final width = req[3]! as int;
    final height = req[4]! as int;
    final colorArgb = req[5] as int?;
    final resolvedImages = req.length > 6
        ? req[6] as Map<int, PixelVectorImage>?
        : null;

    try {
      if (incomingScene != null) {
        scenes.remove(sceneId);
        scenes[sceneId] = incomingScene;
        if (scenes.length > 160) {
          scenes.remove(scenes.keys.first);
        }
      } else if (scenes.length > 1) {
        final hit = scenes.remove(sceneId);
        if (hit != null) scenes[sceneId] = hit;
      }
      final scene = scenes[sceneId];
      if (scene == null) {
        replyPort.send(<Object?>[jobId, 'missing scene $sceneId']);
        return;
      }

      final pixelCount = width * height;
      if (scratchBuf == null || scratchBuf!.typedList.length < pixelCount) {
        scratchBuf?.dispose();
        scratchBuf = NativePixelBuffer(pixelCount);
      }
      scratchBuf!.typedList.fillRange(0, pixelCount, 0);

      final surface = PixelBufferSurface.borrowed(width, height, scratchBuf!);
      try {
        final canvas = backend.openCanvas(surface);
        try {
          scene.draw(
            canvas,
            viewport: Rect2D.fromLTWH(
              0,
              0,
              width.toDouble(),
              height.toDouble(),
            ),
            context: FastSvgDrawContext(
              currentColor: colorArgb == null ? null : Color32(colorArgb),
              resolvedImages: resolvedImages ?? const {},
            ),
          );
        } finally {
          canvas.dispose();
        }
        final bgra = surface.copyBgraBytes();
        final transferable = TransferableTypedData.fromList(<TypedData>[bgra]);
        replyPort.send(<Object?>[jobId, transferable]);
      } finally {
        surface.dispose();
      }
    } catch (e) {
      replyPort.send(<Object?>[jobId, e.toString()]);
    }
  });
}
