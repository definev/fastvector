import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter/scheduler.dart';

import 'raster_worker_stub.dart'
    if (dart.library.isolate) 'raster_worker_io.dart';

/// Reference-counted GPU texture handle managed by [FastSvgRasterCache].
///
/// Mounted render objects call [pin] while displaying [image] and [unpin] when
/// switching textures or detaching. An evicted entry's [ui.Image] is disposed
/// only after [pinCount] drops to zero and the current frame completes,
/// preventing use-after-dispose crashes on Flutter's Raster thread.
final class FastSvgRasterHandle {
  FastSvgRasterHandle._({
    required this.key,
    required this.image,
    required this.width,
    required this.height,
    required this.byteSize,
  });

  final Object key;
  final ui.Image image;
  final int width;
  final int height;
  final int byteSize;

  int _pinCount = 0;
  bool _evicted = false;
  bool _disposed = false;

  int get pinCount => _pinCount;
  bool get isDisposed => _disposed;

  void pin() {
    if (_disposed) return;
    _pinCount++;
  }

  void unpin() {
    if (_pinCount > 0) _pinCount--;
    if (_evicted && _pinCount == 0 && !_disposed) {
      _scheduleDispose();
    }
  }

  void _markEvicted() {
    _evicted = true;
    if (_pinCount == 0 && !_disposed) {
      _scheduleDispose();
    }
  }

  void _scheduleDispose() {
    if (_disposed) return;
    _disposed = true;
    final img = image;
    try {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        img.dispose();
      });
    } catch (_) {
      img.dispose();
    }
  }
}

/// Bounded shared LRU GPU texture cache (`ui.Image`) rasterized off the UI
/// thread via a persistent multi-core C11/NEON SIMD [SoftwareVectorBackend]
/// worker pool.
///
/// Uploading compact flat RGBA8 textures avoids Impeller's per-frame vector
/// path tessellation, MSAA 4× offscreen attachments, and filter ping-pong
/// buffers—delivering smooth 90–120 FPS pan/zoom frame times with zero
/// UI-thread raster stalls.
final class FastSvgRasterCache {
  FastSvgRasterCache({
    this.maxBytes = 32 * 1024 * 1024,
    this.maxTextureDimension = 768,
    this.dynamicColorMaxDimension = 512,
  });

  /// Shared default texture cache used by [FastSvg] in [FastSvgRenderMode.raster].
  static final FastSvgRasterCache instance = FastSvgRasterCache();

  /// Maximum retained GPU RGBA payload in bytes (default 32 MiB).
  final int maxBytes;

  /// Upper bound on either texture edge in physical pixels (default 768 px).
  final int maxTextureDimension;

  /// Resolution cap applied when a scene's `currentColor` is actively changing.
  final int dynamicColorMaxDimension;

  static const List<int> _buckets = <int>[
    48,
    64,
    96,
    128,
    192,
    256,
    384,
    512,
    768,
    1024,
  ];

  final _entries = <_RasterKey, FastSvgRasterHandle>{};
  final _pending = <_RasterKey, List<_RasterWaiter>>{};
  final _colorChangeTimes = Expando<_ColorRateTracker>();
  final _sceneIds = Expando<int>();
  int _nextSceneId = 1;
  int _currentBytes = 0;

  final FastSvgRasterWorkerPool _workers = FastSvgRasterWorkerPool();

  // Main-isolate fallback scratch (used on Web / widget tests / error fallback).
  SoftwareVectorBackend? _backend;
  NativePixelBuffer? _scratchBuf;
  Timer? _idleTimer;

  /// Retained GPU texture bytes currently tracked in the cache.
  int get currentBytes => _currentBytes;

  /// Number of cached texture entries.
  int get length => _entries.length;

  int _sceneIdFor(FastSvgScene scene) {
    final existing = _sceneIds[scene];
    if (existing != null) return existing;
    final id = _nextSceneId++;
    _sceneIds[scene] = id;
    return id;
  }

  /// Quantizes a requested physical destination size into a reusable bucket
  /// while preserving the scene's aspect ratio.
  (int width, int height) quantizeSize(
    FastSvgScene scene,
    double logicalWidth,
    double logicalHeight,
    double devicePixelRatio, {
    int? currentColorArgb,
  }) {
    final safeW = logicalWidth.isFinite && logicalWidth > 0
        ? logicalWidth
        : scene.width;
    final safeH = logicalHeight.isFinite && logicalHeight > 0
        ? logicalHeight
        : scene.height;
    final rawW = (safeW * devicePixelRatio).ceil().clamp(1, 4096);
    final rawH = (safeH * devicePixelRatio).ceil().clamp(1, 4096);
    final rawMax = math.max(rawW, rawH);

    var cap = maxTextureDimension;
    if (currentColorArgb != null && scene.usesCurrentColor) {
      if (_isColorChangingRapidly(scene, currentColorArgb)) {
        cap = math.min(cap, dynamicColorMaxDimension);
      }
    }

    var bucket = cap;
    for (final b in _buckets) {
      if (b >= rawMax) {
        bucket = math.min(b, cap);
        break;
      }
    }
    if (rawMax > cap) bucket = cap;

    final aspect = safeW > 0 && safeH > 0 ? safeW / safeH : 1.0;
    if (aspect >= 1.0) {
      final h = (bucket / aspect).round().clamp(1, bucket);
      return (bucket, h);
    } else {
      final w = (bucket * aspect).round().clamp(1, bucket);
      return (w, bucket);
    }
  }

  bool _isColorChangingRapidly(FastSvgScene scene, int argb) {
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    var tracker = _colorChangeTimes[scene];
    if (tracker == null) {
      tracker = _ColorRateTracker(argb, nowUs);
      _colorChangeTimes[scene] = tracker;
      return false;
    }
    if (tracker.lastArgb != argb) {
      final dtUs = nowUs - tracker.lastChangeUs;
      tracker.lastArgb = argb;
      tracker.lastChangeUs = nowUs;
      if (dtUs < 2000000) {
        tracker.rapidCount = math.min(tracker.rapidCount + 1, 8);
      } else {
        tracker.rapidCount = 0;
      }
    }
    return tracker.rapidCount >= 1;
  }

  /// Synchronous cache lookup. Returns `null` on cache miss.
  FastSvgRasterHandle? lookup(
    FastSvgScene scene, {
    required int width,
    required int height,
    Color32? currentColor,
    Map<int, PixelVectorImage>? resolvedImages,
  }) {
    final effectiveColor = scene.usesCurrentColor ? currentColor?.argb : null;
    final key = _RasterKey(
      scene,
      width,
      height,
      effectiveColor,
      _hashResolvedImages(resolvedImages),
    );
    final hit = _entries[key];
    if (hit != null && !hit.isDisposed) {
      if (_entries.length > 1) {
        _entries.remove(key);
        _entries[key] = hit;
      }
      return hit;
    }
    return null;
  }

  /// Requests a rasterized GPU texture for [scene]. Returns synchronously if
  /// cached, or dispatches off-main-thread C11/NEON rasterization + GPU upload
  /// and invokes [onReady] once decoded.
  FastSvgRasterHandle? obtain(
    FastSvgScene scene, {
    required int width,
    required int height,
    Color32? currentColor,
    Map<int, PixelVectorImage>? resolvedImages,
    required void Function(FastSvgRasterHandle handle) onReady,
    void Function(Object error, StackTrace stack)? onError,
  }) {
    final effectiveColor = scene.usesCurrentColor ? currentColor?.argb : null;
    final key = _RasterKey(
      scene,
      width,
      height,
      effectiveColor,
      _hashResolvedImages(resolvedImages),
    );
    final hit = _entries[key];
    if (hit != null && !hit.isDisposed) {
      if (_entries.length > 1) {
        _entries.remove(key);
        _entries[key] = hit;
      }
      return hit;
    }

    final waiter = _RasterWaiter(onReady: onReady, onError: onError);
    final waiters = _pending[key];
    if (waiters != null) {
      waiters.add(waiter);
      return null;
    }

    _pending[key] = <_RasterWaiter>[waiter];
    _rasterizeAndUpload(
      key: key,
      scene: scene,
      width: width,
      height: height,
      currentColorArgb: effectiveColor,
      resolvedImages: resolvedImages,
    );
    return null;
  }

  /// Pre-rasterizes and uploads [scene] into the shared GPU texture cache.
  Future<FastSvgRasterHandle> prefetch(
    FastSvgScene scene, {
    required double logicalWidth,
    required double logicalHeight,
    double devicePixelRatio = 2.0,
    Color32? currentColor,
    Map<int, PixelVectorImage>? resolvedImages,
  }) {
    final (w, h) = quantizeSize(
      scene,
      logicalWidth,
      logicalHeight,
      devicePixelRatio,
      currentColorArgb: currentColor?.argb,
    );
    final completer = Completer<FastSvgRasterHandle>();
    final hit = obtain(
      scene,
      width: w,
      height: h,
      currentColor: currentColor,
      resolvedImages: resolvedImages,
      onReady: (handle) {
        if (!completer.isCompleted) completer.complete(handle);
      },
      onError: (error, stack) {
        if (!completer.isCompleted) completer.completeError(error, stack);
      },
    );
    if (hit != null && !completer.isCompleted) {
      completer.complete(hit);
    }
    return completer.future;
  }

  static int _hashResolvedImages(Map<int, PixelVectorImage>? resolvedImages) {
    if (resolvedImages == null || resolvedImages.isEmpty) return 0;
    var hash = resolvedImages.length;
    for (final entry in resolvedImages.entries) {
      hash ^= Object.hash(entry.key, identityHashCode(entry.value));
    }
    return hash;
  }

  void _rasterizeAndUpload({
    required _RasterKey key,
    required FastSvgScene scene,
    required int width,
    required int height,
    required int? currentColorArgb,
    Map<int, PixelVectorImage>? resolvedImages,
  }) {
    final workerFuture = _workers.submit(
      sceneId: _sceneIdFor(scene),
      scene: scene,
      width: width,
      height: height,
      currentColorArgb: currentColorArgb,
      resolvedImages: resolvedImages,
    );
    if (workerFuture != null) {
      workerFuture.then(
        (bgraBytes) {
          if (!_pending.containsKey(key)) return;
          _decodePixels(key, bgraBytes, width, height);
        },
        onError: (_) {
          if (!_pending.containsKey(key)) return;
          _rasterizeSyncFallback(
            key,
            scene,
            width,
            height,
            currentColorArgb,
            resolvedImages,
          );
        },
      );
      return;
    }
    _rasterizeSyncFallback(
      key,
      scene,
      width,
      height,
      currentColorArgb,
      resolvedImages,
    );
  }

  void _rasterizeSyncFallback(
    _RasterKey key,
    FastSvgScene scene,
    int width,
    int height,
    int? currentColorArgb,
    Map<int, PixelVectorImage>? resolvedImages,
  ) {
    final pixelCount = width * height;
    final backend = _backend ??= SoftwareVectorBackend();
    var buf = _scratchBuf;
    if (buf == null || buf.typedList.length < pixelCount) {
      buf?.dispose();
      buf = _scratchBuf = NativePixelBuffer(pixelCount);
    }
    buf.typedList.fillRange(0, pixelCount, 0);

    final surface = PixelBufferSurface.borrowed(width, height, buf);
    try {
      final canvas = backend.openCanvas(surface);
      try {
        scene.draw(
          canvas,
          viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
          context: FastSvgDrawContext(
            currentColor: currentColorArgb == null
                ? null
                : Color32(currentColorArgb),
            resolvedImages: resolvedImages ?? const {},
          ),
        );
      } finally {
        canvas.dispose();
      }
      final bgraBytes = surface.copyBgraBytes();
      _resetIdleTimer();
      _decodePixels(key, bgraBytes, width, height);
    } catch (error, stack) {
      final listeners = _pending.remove(key);
      if (listeners != null) {
        for (final waiter in listeners) {
          waiter.onError?.call(error, stack);
        }
      }
    } finally {
      surface.dispose();
    }
  }

  void _decodePixels(
    _RasterKey key,
    Uint8List bgraBytes,
    int width,
    int height,
  ) {
    final pixelCount = width * height;
    ui.decodeImageFromPixels(
      bgraBytes,
      width,
      height,
      ui.PixelFormat.bgra8888,
      (ui.Image image) {
        final listeners = _pending.remove(key);
        if (listeners == null) {
          image.dispose();
          return;
        }
        final handle = FastSvgRasterHandle._(
          key: key,
          image: image,
          width: width,
          height: height,
          byteSize: pixelCount * 4,
        );
        final retained = maxBytes > 0;
        if (retained) {
          _insert(key, handle);
        }
        for (final waiter in listeners) {
          waiter.onReady(handle);
        }
        if (!retained) {
          handle._markEvicted();
        }
      },
      rowBytes: width * 4,
    );
  }

  void _insert(_RasterKey key, FastSvgRasterHandle handle) {
    final prev = _entries.remove(key);
    if (prev != null) {
      _currentBytes -= prev.byteSize;
      prev._markEvicted();
    }
    _evictIfNeeded(handle.byteSize);
    _entries[key] = handle;
    _currentBytes += handle.byteSize;
  }

  void _evictIfNeeded(int incomingBytes) {
    if (maxBytes <= 0) return;
    if (_currentBytes + incomingBytes > maxBytes) {
      final keysToEvict = <_RasterKey>[];
      var projected = _currentBytes;
      for (final e in _entries.entries) {
        if (projected + incomingBytes <= maxBytes) break;
        if (e.value.pinCount == 0) {
          keysToEvict.add(e.key);
          projected -= e.value.byteSize;
        }
      }
      for (final k in keysToEvict) {
        final removed = _entries.remove(k);
        if (removed != null) {
          _currentBytes -= removed.byteSize;
          removed._markEvicted();
        }
      }
    }
    final hardLimit = (maxBytes * 3) ~/ 2;
    while (_entries.isNotEmpty && _currentBytes + incomingBytes > hardLimit) {
      final oldestKey = _entries.keys.first;
      final removed = _entries.remove(oldestKey);
      if (removed != null) {
        _currentBytes -= removed.byteSize;
        removed._markEvicted();
      }
    }
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (!_workers.isSupported) return;
    _idleTimer = Timer(const Duration(seconds: 3), _releaseScratch);
  }

  void _releaseScratch() {
    _idleTimer?.cancel();
    _idleTimer = null;
    _scratchBuf?.dispose();
    _scratchBuf = null;
    _backend?.dispose();
    _backend = null;
  }

  /// Evicts all cached GPU textures and releases worker/scratch resources.
  void clear() {
    for (final handle in _entries.values) {
      handle._markEvicted();
    }
    _entries.clear();
    final pendingWaiters = _pending.values.toList(growable: false);
    _pending.clear();
    _currentBytes = 0;
    _releaseScratch();
    _workers.dispose();
    if (pendingWaiters.isNotEmpty) {
      final error = StateError('FastSvgRasterCache cleared');
      final stack = StackTrace.current;
      for (final waiters in pendingWaiters) {
        for (final waiter in waiters) {
          waiter.onError?.call(error, stack);
        }
      }
    }
  }
}

final class _RasterWaiter {
  const _RasterWaiter({required this.onReady, this.onError});

  final void Function(FastSvgRasterHandle handle) onReady;
  final void Function(Object error, StackTrace stack)? onError;
}

final class _ColorRateTracker {
  _ColorRateTracker(this.lastArgb, this.lastChangeUs);
  int lastArgb;
  int lastChangeUs;
  int rapidCount = 0;
}

final class _RasterKey {
  const _RasterKey(
    this.scene,
    this.width,
    this.height,
    this.colorArgb,
    this.resolvedImagesHash,
  );

  final FastSvgScene scene;
  final int width;
  final int height;
  final int? colorArgb;
  final int resolvedImagesHash;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _RasterKey &&
          identical(scene, other.scene) &&
          width == other.width &&
          height == other.height &&
          colorArgb == other.colorArgb &&
          resolvedImagesHash == other.resolvedImagesHash);

  @override
  int get hashCode => Object.hash(
    identityHashCode(scene),
    width,
    height,
    colorArgb,
    resolvedImagesHash,
  );
}
