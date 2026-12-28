import 'dart:async';
import 'dart:math' as math;

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'fast_svg_source.dart';
import 'fast_svg_widget.dart' show FastSvgErrorBuilder;
import 'file_type.dart';
import 'morph_frames.dart';
import 'scene_cache.dart';

/// Ready-made spring descriptions for [AnimatedFastSvg] transitions.
abstract final class FastSvgMorphSprings {
  /// A critically damped transition without overshoot.
  static const smooth = SpringDescription(mass: 1, stiffness: 170, damping: 26);

  /// A fast, crisp transition with subtle overshoot.
  static const snappy = SpringDescription(mass: 1, stiffness: 420, damping: 30);

  /// A lively transition with visible overshoot.
  static const bouncy = SpringDescription(mass: 1, stiffness: 420, damping: 18);
}

/// Controlled SVG morph widget driven by any [Animation<double>] [progress]
/// (e.g., gestures, scroll position, or an explicit `AnimationController`).
///
/// Repaints directly on every [progress] tick without rebuilding the widget
/// tree or allocating intermediate geometry buffers.
class FastSvgMorph extends StatefulWidget {
  /// Morphs between two precompiled [FastSvgScene]s.
  FastSvgMorph.scenes({
    super.key,
    required FastSvgScene from,
    required FastSvgScene to,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : fromSource = FastSvgSource.scene(from),
       toSource = FastSvgSource.scene(to),
       plan = null,
       frames = null,
       sceneCache = null,
       placeholderBuilder = null,
       errorBuilder = null;

  /// Parses two SVG XML strings and morphs between them.
  FastSvgMorph.strings({
    super.key,
    required String from,
    required String to,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.errorBuilder,
  }) : fromSource = FastSvgSource.string(from, compileOptions: compileOptions),
       toSource = FastSvgSource.string(to, compileOptions: compileOptions),
       plan = null,
       frames = null,
       sceneCache = null,
       placeholderBuilder = null;

  /// Loads two Flutter SVG assets and morphs between them.
  FastSvgMorph.assets({
    super.key,
    required String from,
    required String to,
    required this.progress,
    AssetBundle? bundle,
    String? package,
    this.sceneCache,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : fromSource = FastSvgSource.asset(
         from,
         bundle: bundle,
         package: package,
         compileOptions: compileOptions,
       ),
       toSource = FastSvgSource.asset(
         to,
         bundle: bundle,
         package: package,
         compileOptions: compileOptions,
       ),
       plan = null,
       frames = null;

  /// Reads two local SVG [File]s and morphs between them.
  FastSvgMorph.files({
    super.key,
    required File from,
    required File to,
    required this.progress,
    int? maximumFileBytes,
    this.sceneCache,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : fromSource = FastSvgSource.file(
         from,
         maximumFileBytes: maximumFileBytes,
         compileOptions: compileOptions,
       ),
       toSource = FastSvgSource.file(
         to,
         maximumFileBytes: maximumFileBytes,
         compileOptions: compileOptions,
       ),
       plan = null,
       frames = null;

  /// Fetches two remote SVGs over HTTP(S) and morphs between them.
  FastSvgMorph.networks({
    super.key,
    required String from,
    required String to,
    required this.progress,
    Map<String, String>? headers,
    String? sourceCacheDirectory,
    int? maximumNetworkBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? networkLoader,
    this.sceneCache,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : fromSource = FastSvgSource.network(
         from,
         headers: headers,
         sourceCacheDirectory: sourceCacheDirectory,
         maximumNetworkBytes: maximumNetworkBytes,
         maximumSourceCacheBytes: maximumSourceCacheBytes,
         responseTimeout: responseTimeout,
         networkLoader: networkLoader,
         compileOptions: compileOptions,
       ),
       toSource = FastSvgSource.network(
         to,
         headers: headers,
         sourceCacheDirectory: sourceCacheDirectory,
         maximumNetworkBytes: maximumNetworkBytes,
         maximumSourceCacheBytes: maximumSourceCacheBytes,
         responseTimeout: responseTimeout,
         networkLoader: networkLoader,
         compileOptions: compileOptions,
       ),
       plan = null,
       frames = null;

  /// Morphs between any two [FastSvgSource]s (even of different kinds, such as
  /// an asset and a network SVG).
  const FastSvgMorph.sources({
    super.key,
    required FastSvgSource from,
    required FastSvgSource to,
    required this.progress,
    this.sceneCache,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : fromSource = from,
       toSource = to,
       plan = null,
       frames = null;

  /// Morphs using a caller-owned, precomputed [FastSvgMorphPlan].
  const FastSvgMorph.plan({
    super.key,
    required FastSvgMorphPlan this.plan,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : fromSource = null,
       toSource = null,
       frames = null,
       pointCount = null,
       sceneCache = null,
       placeholderBuilder = null,
       errorBuilder = null;

  /// Renders a repeating morph backed by a caller-owned [FastSvgMorphFrames]
  /// discrete picture cache.
  const FastSvgMorph.frames({
    super.key,
    required FastSvgMorphFrames this.frames,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : fromSource = null,
       toSource = null,
       plan = null,
       currentColor = null,
       tint = null,
       tokens = null,
       palette = null,
       idOverrides = null,
       classOverrides = null,
       strokeWidthScale = 1.0,
       pointCount = null,
       sceneCache = null,
       placeholderBuilder = null,
       errorBuilder = null;

  final FastSvgSource? fromSource;
  final FastSvgSource? toSource;
  final FastSvgMorphPlan? plan;
  final FastSvgMorphFrames? frames;

  /// Normalized animation progress (`0.0` = `from`, `1.0` = `to`).
  /// Values outside `[0, 1]` are clamped to `[0, 1]` for controlled morphs.
  final Animation<double> progress;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool matchTextDirection;
  final Color? currentColor;
  final Color? tint;
  final Map<String, Color>? tokens;
  final FastSvgPalette? palette;
  final Map<String, FastSvgNodeOverride>? idOverrides;
  final Map<String, FastSvgNodeOverride>? classOverrides;
  final double strokeWidthScale;
  final int? pointCount;
  final FastSvgSceneCache? sceneCache;
  final String? semanticsLabel;
  final bool excludeFromSemantics;
  final WidgetBuilder? placeholderBuilder;
  final FastSvgErrorBuilder? errorBuilder;

  bool get _needsAmbientBundle =>
      (fromSource is FastSvgAssetSource &&
          (fromSource as FastSvgAssetSource).bundle == null) ||
      (toSource is FastSvgAssetSource &&
          (toSource as FastSvgAssetSource).bundle == null);

  @override
  State<FastSvgMorph> createState() => _FastSvgMorphState();
}

final class _FastSvgMorphState extends State<FastSvgMorph> {
  FastSvgMorphPlan? _plan;
  FastSvgMorphScratch? _scratch;
  Object? _loadError;
  AssetBundle? _ambientBundle;
  FastSvgCancelToken? _cancelToken;
  int _loadGeneration = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (!widget._needsAmbientBundle) {
      _initialized = true;
      _syncPlan();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextBundle = widget._needsAmbientBundle
        ? DefaultAssetBundle.of(context)
        : null;
    if (!_initialized || !identical(nextBundle, _ambientBundle)) {
      _ambientBundle = nextBundle;
      _initialized = true;
      _syncPlan();
    }
  }

  @override
  void didUpdateWidget(FastSvgMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        !identical(widget.plan, oldWidget.plan) ||
        !identical(widget.frames, oldWidget.frames) ||
        widget.fromSource != oldWidget.fromSource ||
        widget.toSource != oldWidget.toSource ||
        widget.pointCount != oldWidget.pointCount ||
        !identical(widget.sceneCache, oldWidget.sceneCache);
    if (changed) {
      _ambientBundle = widget._needsAmbientBundle
          ? DefaultAssetBundle.of(context)
          : null;
      _syncPlan();
    }
  }

  @override
  void dispose() {
    _cancelLoad();
    super.dispose();
  }

  void _cancelLoad() {
    _loadGeneration++;
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  void _retry() {
    _syncPlan(forceReload: true);
    if (mounted) setState(() {});
  }

  void _syncPlan({bool forceReload = false}) {
    _cancelLoad();
    _loadError = null;

    if (widget.frames != null) {
      _plan = null;
      _scratch = null;
      return;
    }
    if (widget.plan case final explicit?) {
      _plan = explicit;
      _scratch = explicit.createScratch();
      return;
    }

    final fromSrc = widget.fromSource!;
    final toSrc = widget.toSource!;
    final cache = widget.sceneCache ?? FastSvgSceneCache.instance;

    if (!forceReload) {
      try {
        final fromSync = _tryResolveSourceSync(fromSrc, cache, _ambientBundle);
        final toSync = _tryResolveSourceSync(toSrc, cache, _ambientBundle);
        if (fromSync != null && toSync != null) {
          _plan = FastSvgMorphPlan(
            from: fromSync,
            to: toSync,
            pointCount: widget.pointCount,
          );
          _scratch = _plan!.createScratch();
          return;
        }
      } catch (error, stack) {
        _loadError = error;
        if (widget.errorBuilder == null) {
          Error.throwWithStackTrace(error, stack);
        }
        return;
      }
    }

    final gen = _loadGeneration;
    final token = _cancelToken = FastSvgCancelToken();
    final future = Future.wait<FastSvgScene>(<Future<FastSvgScene>>[
      _loadSourceAsync(
        fromSrc,
        cache,
        _ambientBundle,
        cancelToken: token,
        forceReload: forceReload,
      ),
      _loadSourceAsync(
        toSrc,
        cache,
        _ambientBundle,
        cancelToken: token,
        forceReload: forceReload,
      ),
    ]);
    unawaited(
      future.then(
        (scenes) {
          if (!mounted || gen != _loadGeneration || token.isCancelled) return;
          final nextPlan = FastSvgMorphPlan(
            from: scenes[0],
            to: scenes[1],
            pointCount: widget.pointCount,
          );
          setState(() {
            _plan = nextPlan;
            _scratch = nextPlan.createScratch();
            _loadError = null;
          });
        },
        onError: (Object error, StackTrace stack) {
          if (!mounted ||
              gen != _loadGeneration ||
              token.isCancelled ||
              error is FastSvgNetworkCancelledException) {
            return;
          }
          if (widget.errorBuilder != null) {
            setState(() => _loadError = error);
          } else {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'fastsvg',
                context: ErrorDescription('while loading FastSvgMorph sources'),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.frames case final frames?) {
      return _buildFramesCanvas(
        context: context,
        frames: frames,
        animation: widget.progress,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        alignment: widget.alignment,
        matchTextDirection: widget.matchTextDirection,
        semanticsLabel:
            widget.semanticsLabel ?? frames.plan.toScene.semanticsLabel,
        excludeFromSemantics: widget.excludeFromSemantics,
      );
    }

    if (_loadError != null && widget.errorBuilder != null) {
      return widget.errorBuilder!(context, _loadError!, _retry);
    }

    final activePlan = _plan;
    if (activePlan == null) {
      if (widget.placeholderBuilder != null) {
        return widget.placeholderBuilder!(context);
      }
      return SizedBox(width: widget.width, height: widget.height);
    }

    return _buildMorphCanvas(
      context: context,
      plan: activePlan,
      scratch: _scratch,
      settledScene: null,
      animation: widget.progress,
      clampProgress: true,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      matchTextDirection: widget.matchTextDirection,
      currentColor: widget.currentColor,
      tint: widget.tint,
      tokens: widget.tokens,
      palette: widget.palette,
      idOverrides: widget.idOverrides,
      classOverrides: widget.classOverrides,
      strokeWidthScale: widget.strokeWidthScale,
      semanticsLabel:
          widget.semanticsLabel ?? activePlan.toScene.semanticsLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}

/// Implicitly animated, interruptible, spring-driven SVG morph widget.
///
/// Whenever the target SVG changes (whether passed as a [FastSvgScene],
/// inline XML string, raw bytes, Flutter asset, local [File], remote HTTP(S)
/// URL, or polymorphic [FastSvgSource]), [AnimatedFastSvg] morphs smoothly
/// from whatever shape and colors are currently on screen—even when
/// interrupted mid-transition—preserving directional spring momentum across
/// retargets and settling back onto the exact vector [FastSvgScene] at rest.
///
/// For asynchronous sources (`asset`, `file`, `network`), the currently
/// visible SVG stays on screen while the next source loads via
/// [FastSvgSceneCache] (with automatic cancellation if the source changes
/// again mid-flight), then morphs smoothly as soon as the new scene is ready.
class AnimatedFastSvg extends StatefulWidget {
  /// Displays [scene] and morphs smoothly whenever [scene] changes.
  AnimatedFastSvg.scene(
    FastSvgScene scene, {
    super.key,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : source = FastSvgSource.scene(scene),
       sceneCache = null,
       placeholderBuilder = null,
       errorBuilder = null;

  /// Parses [source] XML and morphs smoothly whenever it changes.
  AnimatedFastSvg.string(
    String source, {
    super.key,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.errorBuilder,
  }) : source = FastSvgSource.string(source, compileOptions: compileOptions),
       sceneCache = null,
       placeholderBuilder = null;

  /// Parses UTF-8 SVG [bytes] and morphs smoothly whenever they change.
  AnimatedFastSvg.memory(
    Uint8List bytes, {
    super.key,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.errorBuilder,
  }) : source = FastSvgSource.memory(bytes, compileOptions: compileOptions),
       sceneCache = null,
       placeholderBuilder = null;

  /// Loads a Flutter SVG asset and morphs automatically whenever [assetName]
  /// changes.
  ///
  /// Compiled scenes are shared through [sceneCache] (defaulting to
  /// [FastSvgSceneCache.instance]), so previously loaded assets morph on
  /// frame 0 with zero async delay.
  AnimatedFastSvg.asset(
    String assetName, {
    super.key,
    AssetBundle? bundle,
    String? package,
    this.sceneCache,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : source = FastSvgSource.asset(
         assetName,
         bundle: bundle,
         package: package,
         compileOptions: compileOptions,
       );

  /// Reads a local SVG [file] and morphs automatically whenever the file
  /// changes (including on-disk edits when [file] is reloaded).
  AnimatedFastSvg.file(
    File file, {
    super.key,
    int? maximumFileBytes,
    this.sceneCache,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : source = FastSvgSource.file(
         file,
         maximumFileBytes: maximumFileBytes,
         compileOptions: compileOptions,
       );

  /// Fetches a remote SVG from [url] and morphs automatically whenever [url]
  /// (or its request parameters) changes.
  ///
  /// Concurrent fetches are coalesced via [sceneCache] and cancelled cleanly
  /// if [url] changes again before the download finishes.
  AnimatedFastSvg.network(
    String url, {
    super.key,
    Map<String, String>? headers,
    String? sourceCacheDirectory,
    int? maximumNetworkBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? networkLoader,
    this.sceneCache,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : source = FastSvgSource.network(
         url,
         headers: headers,
         sourceCacheDirectory: sourceCacheDirectory,
         maximumNetworkBytes: maximumNetworkBytes,
         maximumSourceCacheBytes: maximumSourceCacheBytes,
         responseTimeout: responseTimeout,
         networkLoader: networkLoader,
         compileOptions: compileOptions,
       );

  /// Displays any [FastSvgSource] and morphs automatically whenever [source]
  /// changes—even across different source kinds (e.g., asset → network or
  /// file → scene).
  const AnimatedFastSvg.source(
    this.source, {
    super.key,
    this.sceneCache,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.idOverrides,
    this.classOverrides,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  });

  /// Current SVG source to display and morph toward.
  final FastSvgSource source;

  /// Optional shared scene cache for `asset`, `file`, and `network` sources
  /// (defaults to [FastSvgSceneCache.instance]).
  final FastSvgSceneCache? sceneCache;

  /// Physics spring driving transitions (defaults to [FastSvgMorphSprings.snappy]).
  final SpringDescription spring;

  /// Invoked when the spring settles on the target scene.
  final VoidCallback? onEnd;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool matchTextDirection;
  final Color? currentColor;
  final Color? tint;
  final Map<String, Color>? tokens;
  final FastSvgPalette? palette;
  final Map<String, FastSvgNodeOverride>? idOverrides;
  final Map<String, FastSvgNodeOverride>? classOverrides;
  final double strokeWidthScale;
  final int? pointCount;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  /// Optional widget shown while the initial async source is loading.
  /// Subsequent source changes keep the current SVG visible until the new one
  /// is ready, then morph smoothly into it.
  final WidgetBuilder? placeholderBuilder;

  /// Optional widget shown when loading or parsing fails, with a `retry`
  /// callback to reload the current source.
  final FastSvgErrorBuilder? errorBuilder;

  bool get _needsAmbientBundle =>
      source is FastSvgAssetSource &&
      (source as FastSvgAssetSource).bundle == null;

  @override
  State<AnimatedFastSvg> createState() => _AnimatedFastSvgState();
}

final class _AnimatedFastSvgState extends State<AnimatedFastSvg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1.0,
  );

  FastSvgScene? _settledScene;
  FastSvgMorphPlan? _plan;
  FastSvgMorphScratch? _scratch;
  Object? _loadError;
  AssetBundle? _ambientBundle;
  FastSvgCancelToken? _cancelToken;
  var _loadGeneration = 0;
  var _transitioning = false;
  var _disableAnimations = false;
  var _devicePixelRatio = 1.0;
  var _generation = 0;
  var _initialized = false;

  @override
  void initState() {
    super.initState();
    if (!widget._needsAmbientBundle) {
      _initialized = true;
      _syncSource(isInitial: true, snapshotWidget: widget);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final disable = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _disableAnimations = disable;
    if (disable && _transitioning) {
      _settle(_plan?.toScene ?? _settledScene!);
    }

    final nextBundle = widget._needsAmbientBundle
        ? DefaultAssetBundle.of(context)
        : null;
    if (!_initialized) {
      _ambientBundle = nextBundle;
      _initialized = true;
      _syncSource(isInitial: true, snapshotWidget: widget);
    } else if (!identical(nextBundle, _ambientBundle)) {
      _ambientBundle = nextBundle;
      _syncSource(isInitial: false, snapshotWidget: widget);
    }
  }

  @override
  void didUpdateWidget(AnimatedFastSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sourceChanged =
        widget.source != oldWidget.source ||
        !identical(widget.sceneCache, oldWidget.sceneCache);
    if (!sourceChanged) return;

    _ambientBundle = widget._needsAmbientBundle
        ? DefaultAssetBundle.of(context)
        : null;
    _syncSource(isInitial: false, snapshotWidget: oldWidget);
  }

  @override
  void dispose() {
    _cancelActiveLoad();
    _generation++;
    _controller.dispose();
    super.dispose();
  }

  void _cancelActiveLoad() {
    _loadGeneration++;
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  void _retry() {
    _syncSource(
      isInitial: _settledScene == null && _plan == null,
      snapshotWidget: widget,
      forceReload: true,
    );
    if (mounted) setState(() {});
  }

  void _settle(FastSvgScene target) {
    _generation++;
    _controller
      ..stop()
      ..value = 1.0;
    _plan = null;
    _scratch = null;
    _transitioning = false;
    _settledScene = target;
    _loadError = null;
  }

  void _syncSource({
    required bool isInitial,
    required AnimatedFastSvg snapshotWidget,
    bool forceReload = false,
  }) {
    _cancelActiveLoad();
    _loadError = null;

    final cache = widget.sceneCache ?? FastSvgSceneCache.instance;
    if (!forceReload) {
      try {
        final syncScene = _tryResolveSourceSync(
          widget.source,
          cache,
          _ambientBundle,
        );
        if (syncScene != null) {
          _applyResolvedScene(syncScene, isInitial, snapshotWidget);
          return;
        }
      } catch (error, stack) {
        _loadError = error;
        if (widget.errorBuilder == null) {
          Error.throwWithStackTrace(error, stack);
        }
        return;
      }
    }

    final loadGen = _loadGeneration;
    final token = _cancelToken = FastSvgCancelToken();
    unawaited(
      _loadSourceAsync(
        widget.source,
        cache,
        _ambientBundle,
        cancelToken: token,
        forceReload: forceReload,
      ).then(
        (scene) {
          if (!mounted || loadGen != _loadGeneration || token.isCancelled) {
            return;
          }
          setState(() {
            _applyResolvedScene(
              scene,
              _settledScene == null && _plan == null,
              widget,
            );
          });
        },
        onError: (Object error, StackTrace stack) {
          if (!mounted ||
              loadGen != _loadGeneration ||
              token.isCancelled ||
              error is FastSvgNetworkCancelledException) {
            return;
          }
          if (widget.errorBuilder != null) {
            setState(() => _loadError = error);
          } else {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'fastsvg',
                context: ErrorDescription(
                  'while loading AnimatedFastSvg source',
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _applyResolvedScene(
    FastSvgScene nextScene,
    bool isInitial,
    AnimatedFastSvg snapshotWidget,
  ) {
    _loadError = null;
    if (isInitial || (_settledScene == null && _plan == null)) {
      _settle(nextScene);
      return;
    }
    if (identical(nextScene, _settledScene) && !_transitioning) return;
    _retarget(nextScene, snapshotWidget);
  }

  void _retarget(FastSvgScene nextScene, AnimatedFastSvg previous) {
    if (_disableAnimations || !_isValidSpring(widget.spring)) {
      _settle(nextScene);
      return;
    }

    final gen = ++_generation;
    final rawVelocity = _transitioning && _controller.isAnimating
        ? _controller.velocity
        : 0.0;

    final FastSvgMorphPlan nextPlan;
    final double initialVelocity;
    if (_transitioning && _plan != null) {
      final color =
          previous.currentColor ??
          (_plan!.usesCurrentColor ? IconTheme.of(context).color : null);
      final snap = _plan!.snapshot(
        _controller.value,
        context: FastSvgDrawContext(
          currentColor: color == null ? null : Color32(color.toARGB32()),
          tokens: _convertTokens(previous.tokens),
          palette: previous.palette,
          idOverrides: previous.idOverrides ?? const {},
          classOverrides: previous.classOverrides ?? const {},
        ),
        velocity: rawVelocity,
      );
      nextPlan = FastSvgMorphPlan.fromSnapshot(
        snap,
        nextScene,
        pointCount: widget.pointCount,
      );
      initialVelocity = nextPlan.projectedVelocity;
    } else {
      nextPlan = FastSvgMorphPlan(
        from: _settledScene!,
        to: nextScene,
        pointCount: widget.pointCount,
      );
      initialVelocity = 0.0;
    }

    _plan = nextPlan;
    _scratch = nextPlan.createScratch();
    _transitioning = true;
    _controller.value = 0.0;

    final dim = math.max(
      widget.width ?? nextScene.width,
      widget.height ?? nextScene.height,
    );
    final distanceTolerance = _endpointDistanceTolerance(
      dim,
      _devicePixelRatio,
    );
    final simulation = SpringSimulation(
      widget.spring,
      0.0,
      1.0,
      initialVelocity.clamp(-14.0, 14.0).toDouble(),
      snapToEnd: true,
      tolerance: Tolerance(distance: distanceTolerance),
    );

    unawaited(_runSpring(simulation, nextScene, gen));
  }

  Future<void> _runSpring(
    SpringSimulation simulation,
    FastSvgScene target,
    int gen,
  ) async {
    try {
      await _controller.animateWith(simulation).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || gen != _generation) return;
    setState(() {
      _settle(target);
    });
    widget.onEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null && widget.errorBuilder != null) {
      return widget.errorBuilder!(context, _loadError!, _retry);
    }

    final activePlan = _plan;
    final settled = _settledScene;
    if (activePlan == null && settled == null) {
      if (widget.placeholderBuilder != null) {
        return widget.placeholderBuilder!(context);
      }
      return SizedBox(width: widget.width, height: widget.height);
    }

    return _buildMorphCanvas(
      context: context,
      plan: activePlan,
      scratch: _scratch,
      settledScene: activePlan == null ? settled : null,
      animation: _controller,
      clampProgress: false,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      matchTextDirection: widget.matchTextDirection,
      currentColor: widget.currentColor,
      tint: widget.tint,
      tokens: widget.tokens,
      palette: widget.palette,
      idOverrides: widget.idOverrides,
      classOverrides: widget.classOverrides,
      strokeWidthScale: widget.strokeWidthScale,
      semanticsLabel:
          widget.semanticsLabel ??
          activePlan?.toScene.semanticsLabel ??
          settled?.semanticsLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}

FastSvgScene? _tryResolveSourceSync(
  FastSvgSource source,
  FastSvgSceneCache cache,
  AssetBundle? ambientBundle,
) {
  return switch (source) {
    FastSvgSceneSource(:final scene) => scene,
    FastSvgStringSource(:final svg, :final compileOptions) =>
      FastSvgDocument.parse(svg, options: compileOptions),
    FastSvgMemorySource(:final bytes, :final compileOptions) =>
      FastSvgDocument.parseBytes(bytes, options: compileOptions),
    FastSvgAssetSource(:final bundle, :final compileOptions) => cache.peekAsset(
      bundle ?? ambientBundle ?? rootBundle,
      source.resolvedAssetKey,
      compileOptions: compileOptions,
    ),
    FastSvgNetworkSource(
      :final url,
      :final headers,
      :final sourceCacheDirectory,
      :final maximumNetworkBytes,
      :final networkLoader,
      :final compileOptions,
    ) =>
      () {
        final uri = _parseMorphNetworkUri(url);
        return cache.peekNetwork(
          uri,
          headers: headers,
          compileOptions: compileOptions,
          sourceCacheDirectory: sourceCacheDirectory,
          maximumBytes: maximumNetworkBytes,
          loader: networkLoader,
        );
      }(),
    FastSvgFileSource() => null,
  };
}

Future<FastSvgScene> _loadSourceAsync(
  FastSvgSource source,
  FastSvgSceneCache cache,
  AssetBundle? ambientBundle, {
  required FastSvgCancelToken cancelToken,
  bool forceReload = false,
}) {
  return switch (source) {
    FastSvgSceneSource(:final scene) => Future<FastSvgScene>.value(scene),
    FastSvgStringSource(:final svg, :final compileOptions) =>
      Future<FastSvgScene>.sync(
        () => FastSvgDocument.parse(svg, options: compileOptions),
      ),
    FastSvgMemorySource(:final bytes, :final compileOptions) =>
      Future<FastSvgScene>.sync(
        () => FastSvgDocument.parseBytes(bytes, options: compileOptions),
      ),
    FastSvgAssetSource(:final bundle, :final compileOptions) => cache.loadAsset(
      bundle ?? ambientBundle ?? rootBundle,
      source.resolvedAssetKey,
      compileOptions: compileOptions,
      cancelToken: cancelToken,
      forceReload: forceReload,
    ),
    FastSvgFileSource(
      :final path,
      :final maximumFileBytes,
      :final compileOptions,
    ) =>
      cache.loadFile(
        path,
        compileOptions: compileOptions,
        maximumBytes: maximumFileBytes,
        cancelToken: cancelToken,
        forceReload: forceReload,
      ),
    FastSvgNetworkSource(
      :final url,
      :final headers,
      :final sourceCacheDirectory,
      :final maximumNetworkBytes,
      :final maximumSourceCacheBytes,
      :final responseTimeout,
      :final networkLoader,
      :final compileOptions,
    ) =>
      Future<Uri>.sync(() => _parseMorphNetworkUri(url)).then(
        (uri) => cache.loadNetwork(
          uri,
          headers: headers,
          compileOptions: compileOptions,
          cancelToken: cancelToken,
          sourceCacheDirectory: sourceCacheDirectory,
          maximumBytes: maximumNetworkBytes,
          maximumSourceCacheBytes: maximumSourceCacheBytes,
          responseTimeout: responseTimeout,
          loader: networkLoader,
          forceReload: forceReload,
        ),
      ),
  };
}

Uri _parseMorphNetworkUri(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    throw FastSvgNetworkException(
      Uri(path: url),
      'Invalid network URL: "$url"',
    );
  }
  return uri;
}

bool _isValidSpring(SpringDescription spring) =>
    spring.mass.isFinite &&
    spring.mass > 0 &&
    spring.stiffness.isFinite &&
    spring.stiffness > 0 &&
    spring.damping.isFinite &&
    spring.damping >= 0;

double _endpointDistanceTolerance(double size, double dpr) {
  final pixels = math.max(1.0, size * dpr);
  return (0.25 / pixels).clamp(1e-4, 1e-2).toDouble();
}

Map<String, Color32> _convertTokens(Map<String, Color>? raw) {
  if (raw == null || raw.isEmpty) return const {};
  return {
    for (final e in raw.entries)
      (e.key.startsWith('--') ? e.key : '--${e.key}'): Color32(
        e.value.toARGB32(),
      ),
  };
}

Widget _buildFramesCanvas({
  required BuildContext context,
  required FastSvgMorphFrames frames,
  required Animation<double> animation,
  required double? width,
  required double? height,
  required BoxFit fit,
  required AlignmentGeometry alignment,
  required bool matchTextDirection,
  required String? semanticsLabel,
  required bool excludeFromSemantics,
}) {
  final TextDirection? textDirection =
      matchTextDirection || alignment is! Alignment
      ? Directionality.maybeOf(context)
      : null;
  final resolvedAlignment = alignment is Alignment
      ? alignment
      : alignment.resolve(textDirection);
  final flipHorizontal =
      matchTextDirection && textDirection == TextDirection.rtl;

  Widget child = CustomPaint(
    size: Size(width ?? frames.size.width, height ?? frames.size.height),
    painter: _FastSvgMorphFramesPainter(
      frames: frames,
      animation: animation,
      fit: fit,
      alignment: resolvedAlignment,
      flipHorizontal: flipHorizontal,
    ),
  );
  if (width != null || height != null) {
    child = SizedBox(width: width, height: height, child: child);
  }
  if (!excludeFromSemantics &&
      semanticsLabel != null &&
      semanticsLabel.isNotEmpty) {
    child = Semantics(label: semanticsLabel, image: true, child: child);
  }
  return child;
}

final class _FastSvgMorphFramesPainter extends CustomPainter {
  _FastSvgMorphFramesPainter({
    required this.frames,
    required this.animation,
    required this.fit,
    required this.alignment,
    required this.flipHorizontal,
  }) : super(repaint: animation);

  final FastSvgMorphFrames frames;
  final Animation<double> animation;
  final BoxFit fit;
  final Alignment alignment;
  final bool flipHorizontal;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final src = frames.size;
    final fitted = applyBoxFit(fit, src, size);
    final dstRect = alignment.inscribe(fitted.destination, Offset.zero & size);
    if (dstRect.isEmpty) return;

    final t = animation.value.clamp(0.0, 1.0).toDouble();
    final scaleX = dstRect.width / src.width;
    final scaleY = dstRect.height / src.height;
    final needsTransform =
        flipHorizontal ||
        (scaleX - 1.0).abs() > 1e-6 ||
        (scaleY - 1.0).abs() > 1e-6;

    if (!needsTransform) {
      frames.drawAt(canvas, t, dstRect.topLeft);
      return;
    }

    canvas.save();
    if (flipHorizontal) {
      canvas
        ..translate(dstRect.left + dstRect.right, dstRect.top)
        ..scale(-scaleX, scaleY);
    } else {
      canvas
        ..translate(dstRect.left, dstRect.top)
        ..scale(scaleX, scaleY);
    }
    frames.drawAt(canvas, t);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FastSvgMorphFramesPainter old) =>
      !identical(old.frames, frames) ||
      old.animation != animation ||
      old.fit != fit ||
      old.alignment != alignment ||
      old.flipHorizontal != flipHorizontal;
}

Widget _buildMorphCanvas({
  required BuildContext context,
  required FastSvgMorphPlan? plan,
  required FastSvgMorphScratch? scratch,
  required FastSvgScene? settledScene,
  required Animation<double> animation,
  required bool clampProgress,
  required double? width,
  required double? height,
  required BoxFit fit,
  required AlignmentGeometry alignment,
  required bool matchTextDirection,
  required Color? currentColor,
  required Color? tint,
  required Map<String, Color>? tokens,
  required FastSvgPalette? palette,
  required Map<String, FastSvgNodeOverride>? idOverrides,
  required Map<String, FastSvgNodeOverride>? classOverrides,
  required double strokeWidthScale,
  required String? semanticsLabel,
  required bool excludeFromSemantics,
}) {
  final usesCurrentColor =
      plan?.usesCurrentColor ?? settledScene?.usesCurrentColor ?? false;
  Color32? currentColor32;
  if (currentColor != null) {
    currentColor32 = Color32(currentColor.toARGB32());
  } else if (usesCurrentColor) {
    final inherited = IconTheme.of(context).color;
    if (inherited != null) {
      currentColor32 = Color32(inherited.toARGB32());
    }
  }

  final drawContext = FastSvgDrawContext(
    currentColor: currentColor32,
    tint: tint == null ? null : Color32(tint.toARGB32()),
    tokens: _convertTokens(tokens),
    palette: palette,
    idOverrides: idOverrides ?? const {},
    classOverrides: classOverrides ?? const {},
    strokeWidthScale: strokeWidthScale,
  );

  final TextDirection? textDirection =
      matchTextDirection || alignment is! Alignment
      ? Directionality.maybeOf(context)
      : null;
  final resolvedAlignment = alignment is Alignment
      ? alignment
      : alignment.resolve(textDirection);
  final flipHorizontal =
      matchTextDirection && textDirection == TextDirection.rtl;

  final intrinsicW = width ?? plan?.toWidth ?? settledScene?.width ?? 24.0;
  final intrinsicH = height ?? plan?.toHeight ?? settledScene?.height ?? 24.0;

  Widget child = CustomPaint(
    size: Size(intrinsicW, intrinsicH),
    painter: _FastSvgMorphPainter(
      plan: plan,
      scratch: scratch,
      settledScene: settledScene,
      animation: animation,
      clampProgress: clampProgress,
      fit: fit,
      alignment: resolvedAlignment,
      flipHorizontal: flipHorizontal,
      drawContext: drawContext,
    ),
  );

  if (width != null || height != null) {
    child = SizedBox(width: width, height: height, child: child);
  }

  if (!excludeFromSemantics &&
      semanticsLabel != null &&
      semanticsLabel.isNotEmpty) {
    child = Semantics(label: semanticsLabel, image: true, child: child);
  }

  return child;
}

final class _FastSvgMorphPainter extends CustomPainter {
  _FastSvgMorphPainter({
    required this.plan,
    required this.scratch,
    required this.settledScene,
    required this.animation,
    required this.clampProgress,
    required this.fit,
    required this.alignment,
    required this.flipHorizontal,
    required this.drawContext,
  }) : super(repaint: plan != null ? animation : null);

  final FastSvgMorphPlan? plan;
  final FastSvgMorphScratch? scratch;
  final FastSvgScene? settledScene;
  final Animation<double> animation;
  final bool clampProgress;
  final BoxFit fit;
  final Alignment alignment;
  final bool flipHorizontal;
  final FastSvgDrawContext drawContext;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final activePlan = plan;
    final double srcW;
    final double srcH;
    final double t;
    if (activePlan != null) {
      t = clampProgress
          ? animation.value.clamp(0.0, 1.0).toDouble()
          : animation.value;
      srcW = activePlan.widthAt(t);
      srcH = activePlan.heightAt(t);
    } else if (settledScene case final scene?) {
      t = 1.0;
      srcW = scene.width;
      srcH = scene.height;
    } else {
      return;
    }
    if (srcW <= 0 || srcH <= 0) return;

    final fitted = applyBoxFit(fit, Size(srcW, srcH), size);
    final dstRect = alignment.inscribe(fitted.destination, Offset.zero & size);
    if (dstRect.isEmpty) return;

    final viewport = Rect2D.fromLTRB(
      dstRect.left,
      dstRect.top,
      dstRect.right,
      dstRect.bottom,
    );

    if (flipHorizontal) {
      canvas
        ..save()
        ..translate(dstRect.left + dstRect.right, 0)
        ..scale(-1, 1);
    }

    final vectorCanvas = FlutterVectorCanvas(canvas);
    if (activePlan != null) {
      activePlan.draw(
        vectorCanvas,
        t,
        viewport: viewport,
        context: drawContext,
        scratch: scratch,
      );
    } else if (settledScene case final scene?) {
      scene.draw(vectorCanvas, viewport: viewport, context: drawContext);
    }

    if (flipHorizontal) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FastSvgMorphPainter old) =>
      !identical(old.plan, plan) ||
      !identical(old.settledScene, settledScene) ||
      old.animation != animation ||
      old.clampProgress != clampProgress ||
      old.fit != fit ||
      old.alignment != alignment ||
      old.flipHorizontal != flipHorizontal ||
      old.drawContext.currentColor != drawContext.currentColor ||
      old.drawContext.tint != drawContext.tint ||
      old.drawContext.palette != drawContext.palette ||
      old.drawContext.strokeWidthScale != drawContext.strokeWidthScale ||
      !mapEquals(old.drawContext.tokens, drawContext.tokens) ||
      !mapEquals(old.drawContext.idOverrides, drawContext.idOverrides) ||
      !mapEquals(old.drawContext.classOverrides, drawContext.classOverrides);
}
