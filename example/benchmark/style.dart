// Native profile benchmark. Driven by benchmark/style.mjs via the VM service.
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie/src/flutter/composition.dart'
    show CompositionPlayback;
import 'package:fastlottie/src/flutter/player.dart' show PlaybackSampling;
import 'package:fastlottie_core/fastlottie_core.dart' show runInCompilePool;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _themes = ['Coral', 'Lagoon', 'Aurora'];

// Reconstruct the earlier decoder path. Only the original archive is cached.
// The full JSON merge, compile, hash and optional vector preparation run in
// the same native compile pool as the old demo.
FastLottieComposition _compile(
  List<int> bundle,
  FastLottieOptions options,
  bool prepare,
) {
  final json = decodeLottieBytes(
    bundle,
    animationId: options.animationId,
    themeId: options.style.themeId,
  );
  final result = FastLottieComposition.fromBytes(json, options: options);
  result.contentKey;
  if (prepare) result.prepareForPlayback();
  return result;
}

// Scale the scene in memory, preserving animation, palette and canvas size.
Uint8List _grid(Uint8List source) {
  final input = ZipDecoder().decodeBytes(source);
  final output = Archive();
  for (final file in input) {
    if (file.name != 'a/Orbit.json') {
      output.add(ArchiveFile.bytes(file.name, file.content));
      continue;
    }
    final doc = jsonDecode(utf8.decode(file.content)) as Map;
    final layer = (doc['layers'] as List).single as Map;
    doc['layers'] = [
      for (int i = 0; i < 16; i++)
        {
          ...layer,
          'ind': i + 1,
          'ks': {
            ...layer['ks'] as Map,
            's': {
              'k': [25, 25],
            },
            'p': {
              'k': [80 * (i % 4), 80 * (i ~/ 4)],
            },
          },
        },
    ];
    output.add(ArchiveFile.string(file.name, jsonEncode(doc)));
  }
  return ZipEncoder().encodeBytes(output);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bytes = Uint8List.sublistView(
    await rootBundle.load('assets/showcase/cosmos.lottie'),
  );
  runApp(_Bench([bytes, _grid(bytes)]));
}

class _Bench extends StatefulWidget {
  const _Bench(this.sources);
  final List<Uint8List> sources;
  @override
  State<_Bench> createState() => _BenchState();
}

enum _Method { playback, live, sync, pool, properties }

enum _Change { none, indexed, color, opacity, scale, combined }

class _BenchState extends State<_Bench> with SingleTickerProviderStateMixin {
  late final _ticker = createTicker(_tick);
  late final _binding = SchedulerBinding.instance;
  // Keep just one source alive during the properties suite, including the
  // unindexed control. The other suites explicitly need both templates.
  FastLottieComposition? _propertyBase;
  (int, bool)? _baseKey;
  late _Change _change;
  final _layers = LottieTarget.path(['*']);
  final _body = LottieTarget.slot('body');
  late final _base = [
    for (final b in widget.sources)
      FastLottieComposition.fromBytes(
        b,
        options: FastLottieOptions(
          animationId: 'Orbit',
          style: FastLottieStyle(themeId: 'Coral'),
        ),
      ),
  ];
  final _progress = ValueNotifier<double>(0);
  late final _controller = Animation<double>.fromValueListenable(_progress);
  FastLottieComposition? _current;
  FastLottieRasterCache? _cache;
  bool _noCache = false;
  FastLottieRenderMode get _vectorMode => _noCache
      ? const FastLottieRenderMode.vector(cache: FastLottieCache.none)
      : const FastLottieRenderMode.vector();
  final _timings = <ui.FrameTiming>[];
  final _clock = Stopwatch()..start();
  late _Method _method;
  late int _slots, _source, _count, _index, _inFlight, _maxPending, _accepted;
  late Int64List _latencies, _frames, _timestamps;
  final _rss = <int>[];
  int _seed = 0;
  Completer<void>? _done;

  @override
  void initState() {
    super.initState();
    _binding.addTimingsCallback(_onTimings);
    registerExtension('ext.fastlottie.bench', (_, args) async {
      try {
        return ServiceExtensionResponse.result(jsonEncode(await _run(args)));
      } catch (e, stack) {
        return ServiceExtensionResponse.error(
          ServiceExtensionResponse.extensionError,
          '$e\n$stack',
        );
      }
    });
  }

  void _onTimings(List<ui.FrameTiming> batch) {
    if (_done != null) _timings.addAll(batch);
  }

  (String, Map<String, Color>?) _style(int i) {
    if (_slots == 0) return (_themes[(i + 1) % 3], null);
    final rgb = ((i + _seed) * 0x9e3779) & 0xffffff;
    return (
      'Aurora',
      {
        'body': Color(0xff000000 | rgb),
        if (_slots == 4) ...{
          'light': Color(0xff000000 | (rgb ^ 0x888888)),
          'shade': Color(0xff000000 | (rgb ^ 0x444444)),
          'ice': Color(0xff000000 | (rgb ^ 0xaaaaaa)),
        },
      },
    );
  }

  FastLottieStyle _values(String theme, Map<String, Color>? colors) =>
      FastLottieStyle(
        themeId: theme,
        values: [
          if (colors != null)
            for (final e in colors.entries)
              LottieTarget.slot(e.key).color(e.value),
        ],
      );
  FastLottieOptions _options(String theme, Map<String, Color>? colors) =>
      FastLottieOptions(animationId: 'Orbit', style: _values(theme, colors));

  FastLottieComposition _prepareProperties() {
    final indexed = _change != _Change.none && _change != _Change.color;
    final key = (_source, indexed);
    if (_baseKey != key) {
      _propertyBase = FastLottieComposition.fromBytes(
        widget.sources[_source],
        options: FastLottieOptions(
          animationId: 'Orbit',
          indexProperties: indexed,
        ),
      );
      _baseKey = key;
    }
    return _propertyBase!;
  }

  FastLottieStyle _propertyStyle(int i) {
    // A repeating triangular gesture. Keep consecutive values distinct and
    // the animation visible. RGB remains unique to exercise cache pressure.
    final step = (i + _seed) % 180;
    final t = (step <= 90 ? step : 180 - step) / 90;
    final combined = _change == _Change.combined;
    return FastLottieStyle(
      values: [
        if (combined || _change == _Change.color)
          _body.rgb(((i + _seed) * 0x9e3779) & 0xffffff),
        if (combined || _change == _Change.opacity)
          _layers.opacity(.3 + .7 * t),
        if (combined || _change == _Change.scale) _layers.scaleBy(.7 + .3 * t),
      ],
    );
  }

  void _updateProperties(int i) {
    if (_change == _Change.none || _change == _Change.indexed) return;
    final start = _clock.elapsedMicroseconds;
    final next = _current!.withStyle(_propertyStyle(i));
    _latencies[i] = _clock.elapsedMicroseconds - start;
    if (identical(next, _current)) throw StateError('Unchanged style');
    _accepted++;
    setState(() => _current = next);
  }

  void _tick(Duration elapsed) {
    final i = _index++;
    if (i == _count) {
      _ticker.stop();
      if (_inFlight == 0) _done!.complete();
      return;
    }
    _frames[i] = _binding.platformDispatcher.frameData.frameNumber;
    _timestamps[i] = _binding.currentSystemFrameTimeStamp.inMicroseconds;
    _progress.value = (elapsed.inMicroseconds % 4000000) / 4000000;
    if (i % 30 == 0) _rss.add(ProcessInfo.currentRss);
    if (_method == _Method.playback) return;
    if (_method == _Method.properties) return _updateProperties(i);
    final (theme, colors) = _style(i);
    final start = _clock.elapsedMicroseconds;
    if (_method == _Method.pool) {
      _inFlight++;
      if (_inFlight > _maxPending) _maxPending = _inFlight;
      unawaited(
        runInCompilePool(
          widget.sources[_source],
          _options(theme, colors),
          true,
          _compile,
        ).then(
          (next) {
            _latencies[i] = _clock.elapsedMicroseconds - start;
            // The demo ignores stale results on rapid changes.
            if (i == _index - 1) {
              _accepted++;
              setState(() => _current = next);
            }
            _inFlight--;
            if (_index > _count && _inFlight == 0) _done!.complete();
          },
          onError: (Object e, StackTrace s) {
            _ticker.stop();
            if (!_done!.isCompleted) _done!.completeError(e, s);
          },
        ),
      );
      return;
    }
    final next = _method == _Method.live
        ? _current!.withStyle(_values(theme, colors))
        : _compile(widget.sources[_source], _options(theme, colors), true);
    _latencies[i] = _clock.elapsedMicroseconds - start;
    _accepted++;
    setState(() => _current = next);
  }

  Map<String, int> _stats(Iterable<int> samples) {
    final values = samples.toList()..sort();
    if (values.isEmpty) return {};
    int p(double q) => values[(q * values.length).ceil() - 1];
    return {'p50': p(.5), 'p95': p(.95), 'p99': p(.99), 'max': values.last};
  }

  // Deliberately construct an independent player on each iteration. Widget
  // scene transfer is measured separately by the vector suite.
  Map<String, Object> _stages(int source) {
    var current = _base[source];
    _slots = 4;
    final samples = <String, List<int>>{
      for (final name in ['style', 'sample', 'fork', 'firstDraw', 'nextDraw'])
        name: [],
    };
    for (var i = 0; i < 220; i++) {
      final (theme, colors) = _style(i);
      var last = _clock.elapsedMicroseconds;
      void mark(String name) {
        final now = _clock.elapsedMicroseconds;
        if (i >= 20) samples[name]!.add(now - last);
        last = now;
      }

      current = current.withStyle(_values(theme, colors));
      mark('style');
      current.canonicalFrame(25);
      mark('sample');
      current.recycleScene(current.takeScene());
      mark('fork');
      final player = FastLottiePlayer(current);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      const rect = ui.Rect.fromLTWH(0, 0, 256, 256);
      player.draw(canvas, rect, .25);
      mark('firstDraw');
      player.draw(canvas, rect, .5);
      mark('nextDraw');
      recorder.endRecording().dispose();
      player.dispose();
    }
    return samples.map((k, v) => MapEntry(k, _stats(v)));
  }

  // Exercise the same private scene hand-off as the widget. The second
  // draw uses the same style and a different sample, after the warm-up draw.
  Map<String, Object> _transferStages() {
    var current = _prepareProperties();
    final samples = <String, List<int>>{
      for (final name in [
        'style',
        'player',
        'transfer',
        'dispose',
        'firstDraw',
        'nextDraw',
      ])
        name: [],
    };
    var player = FastLottiePlayer(current, mode: _vectorMode);
    const rect = ui.Rect.fromLTWH(0, 0, 256, 256);
    var recorded = 0;
    try {
      final warm = ui.PictureRecorder();
      player.draw(ui.Canvas(warm), rect, 0);
      warm.endRecording().dispose();
      for (var i = 0; i < 220; i++) {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        var last = _clock.elapsedMicroseconds;
        void mark(String name) {
          final now = _clock.elapsedMicroseconds;
          if (i >= 20) samples[name]!.add(now - last);
          last = now;
        }

        current = current.withStyle(_propertyStyle(i));
        mark('style');
        final previous = player;
        player = FastLottiePlayer(current, mode: _vectorMode);
        mark('player');
        final transferred = player.inheritVectorScene(previous);
        mark('transfer');
        previous.dispose();
        mark('dispose');
        if (!transferred) throw StateError('Vector scene transfer failed');
        player.draw(canvas, rect, .25);
        mark('firstDraw');
        if (i >= 20) recorded += player.cachedFrames;
        player.draw(canvas, rect, .5);
        mark('nextDraw');
        recorder.endRecording().dispose();
      }
      return {
        'firstDrawPictures': recorded,
        'samples': samples['firstDraw']!.length,
        'stagesUs': samples.map((k, v) => MapEntry(k, _stats(v))),
      };
    } finally {
      player.dispose();
    }
  }

  Map<String, int> _cacheStats() {
    final c = _cache;
    if (c == null) return {};
    if (c.lastError != null) throw StateError('${c.lastError}');
    return {
      'entries': c.entries,
      'gpu': c.gpuBytes,
      'compressed': c.compressedRamBytes,
      'rendered': c.renderedFrames,
      'hits': c.hits,
      'misses': c.misses,
      'pending': c.pendingFrames,
      'dispatch': c.workerDispatches,
    };
  }

  Future<Map<String, Object>> _run(Map<String, String> args) async {
    if (_done != null) throw StateError('Already running');
    final view = View.of(context);
    final hz = view.display.refreshRate;
    final budget = 1e6 / hz;
    if (args['action'] == 'propertiesInfo') {
      return {
        'hz': hz,
        'dpr': view.devicePixelRatio,
        'profile': kProfileMode,
        'os': Platform.operatingSystemVersion,
        'dart': Platform.version,
        'pid': pid,
      };
    }
    if (args['action'] == 'info') {
      for (final (j, base) in _base.indexed) {
        _source = j;
        for (final n in [0, 1, 4]) {
          _slots = n;
          for (var i = 0; i < 3; i++) {
            final (theme, colors) = _style(i);
            final a = base.withStyle(_values(theme, colors));
            final b = _compile(
              widget.sources[j],
              _options(theme, colors),
              true,
            );
            if (a.contentKey != b.contentKey) {
              throw StateError('Different content keys');
            }
          }
        }
      }
      return {
        'hz': hz,
        'dpr': view.devicePixelRatio,
        'profile': kProfileMode,
        'os': Platform.operatingSystemVersion,
        'dart': Platform.version,
        'zipBytes': widget.sources.map((b) => b.length).toList(),
        'pid': pid,
      };
    }
    if (args['action'] == 'stages') {
      _source = int.parse(args['source']!);
      _noCache = args['mode'] == 'vector-nocache';
      if (args['change'] == null) return _stages(_source);
      _change = _Change.values.byName(args['change']!);
      return _transferStages();
    }
    if (args['action'] == 'clear') {
      setState(() => _current = null);
      await _binding.endOfFrame;
      _cache?.dispose();
      _cache = null;
      _baseKey = null;
      _propertyBase = null;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return {'rss': ProcessInfo.currentRss};
    }
    if (args['action'] == 'memory') {
      return {'rss': ProcessInfo.currentRss, ..._cacheStats()};
    }
    _method = _Method.values.byName(args['method']!);
    _slots = int.parse(args['slots']!);
    _source = int.parse(args['source']!);
    _count = int.parse(args['frames']!);
    _seed += _count + 1;
    _noCache = args['mode'] == 'vector-nocache';
    if (args['mode'] == 'raster') _cache ??= FastLottieRasterCache();
    if ((_cache != null) != (args['mode'] == 'raster')) {
      throw StateError('Clear cache first');
    }
    _change = _Change.values.byName(args['change'] ?? 'none');
    final base = _method == _Method.properties
        ? _prepareProperties()
        : _base[_source];
    setState(() => _current = base);
    await _binding.endOfFrame;
    _index = _inFlight = _accepted = _maxPending = 0;
    _latencies = Int64List(_count);
    _frames = Int64List(_count);
    _timestamps = Int64List(_count);
    _timings.clear();
    _rss.clear();
    final done = _done = Completer<void>();
    unawaited(_ticker.start());
    await done.future;
    final endRss = ProcessInfo.currentRss;
    final cache = _cacheStats();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _done = null;
    final ids = _frames.toSet();
    final times = _timings.where((t) => ids.contains(t.frameNumber)).toList();
    final intervals = [
      for (var i = 1; i < _count; i++) _timestamps[i] - _timestamps[i - 1],
    ];
    final result = <String, Object>{
      'hz': hz,
      'endHz': view.display.refreshRate,
      'bindings': base.bindings.length,
      'timings': times.length,
      'uniqueIds': ids.length,
      'accepted': _accepted,
      'maxPending': _maxPending,
      'updateUs': _stats(_latencies),
      'uiUs': _stats(times.map((t) => t.buildDuration.inMicroseconds)),
      'rasterUs': _stats(times.map((t) => t.rasterDuration.inMicroseconds)),
      'spanUs': _stats(times.map((t) => t.totalSpan.inMicroseconds)),
      'slowUi': times
          .where((t) => t.buildDuration.inMicroseconds > budget)
          .length,
      'slowRaster': times
          .where((t) => t.rasterDuration.inMicroseconds > budget)
          .length,
      'slowFrames': times
          .where(
            (t) =>
                t.buildDuration.inMicroseconds > budget ||
                t.rasterDuration.inMicroseconds > budget,
          )
          .length,
      'slowSpan': times
          .where((t) => t.totalSpan.inMicroseconds > budget)
          .length,
      'intervalUs': _stats(intervals),
      'gaps': intervals.where((n) => n > 1.5 * budget).length,
      'rssSamples': [..._rss, endRss],
      'cache': cache,
    };
    _timings.clear();
    _rss.clear();
    _frames = _timestamps = _latencies = Int64List(0);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return ColoredBox(
      color: const Color(0xff202e58),
      child: Center(
        child: current == null
            ? const SizedBox.shrink()
            : FastLottie(
                composition: current,
                controller: _controller,
                width: 256,
                height: 256,
                mode: _cache == null
                    ? _vectorMode
                    : FastLottieRenderMode.raster(cache: _cache),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _binding.removeTimingsCallback(_onTimings);
    _ticker.dispose();
    _progress.dispose();
    _cache?.dispose();
    super.dispose();
  }
}
