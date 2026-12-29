import 'dart:async';
import 'dart:ui' as ui;

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'fast_svg_controller.dart';
import 'file_type.dart';
import 'raster_cache.dart';
import 'scene_cache.dart';

/// Optional resolver for external (non-`data:`) `<image href="...">` URIs.
///
/// May return encoded image bytes ([Uint8List]) or a pre-decoded [VectorImage].
typedef FastSvgImageResolver = FutureOr<Object?> Function(String href);

/// Builds an error widget when loading or parsing an SVG fails, receiving a
/// [retry] callback that triggers a fresh load.
typedef FastSvgErrorBuilder =
    Widget Function(BuildContext context, Object error, VoidCallback retry);

/// Flutter rendering strategy for [FastSvg].
enum FastSvgRenderMode {
  /// Rasterizes once via FastVector's C11/NEON SIMD backend into a shared
  /// bounded LRU GPU texture (`ui.Image`) and draws a single textured quad per
  /// frame. Avoids Impeller per-frame path tessellation and MSAA offscreen
  /// allocations—delivering smooth 90–120 FPS pan/zoom frame times with zero
  /// UI-thread raster stalls.
  raster,

  /// Draws vectors directly onto Flutter's Canvas (Impeller/Skia) with
  /// backend-cached `ui.Path` objects. Best for infinite zoom or imperative
  /// per-frame [FastSvgController] mutations.
  vector,
}

/// High-performance SVG widget backed by an immutable [FastSvgScene].
///
/// Supports zero-reparse runtime styling via `currentColor` (defaulting to
/// [IconTheme] only when the scene uses `currentColor`), post-compositing
/// [tint], CSS `var(--token)` overrides, SF-Symbols-style [FastSvgPalette]
/// modes, imperative [FastSvgController], and vector hit-testing via
/// [onTapNode].
class FastSvg extends StatefulWidget {
  /// Displays a precompiled immutable [FastSvgScene].
  const FastSvg.scene(
    FastSvgScene this.scene, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : _sourceString = null,
       _sourceBytes = null,
       _assetName = null,
       package = null,
       bundle = null,
       _networkUrl = null,
       headers = null,
       sourceCacheDirectory = null,
       maximumNetworkBytes = null,
       maximumSourceCacheBytes = null,
       responseTimeout = const Duration(seconds: 30),
       networkLoader = null,
       _filePath = null,
       maximumFileBytes = null,
       sceneCache = null,
       compileOptions = const SvgCompileOptions();

  /// Parses and displays an inline SVG XML [source] string.
  const FastSvg.string(
    String source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
    this.compileOptions = const SvgCompileOptions(),
  }) : scene = null,
       _sourceString = source,
       _sourceBytes = null,
       _assetName = null,
       package = null,
       bundle = null,
       _networkUrl = null,
       headers = null,
       sourceCacheDirectory = null,
       maximumNetworkBytes = null,
       maximumSourceCacheBytes = null,
       responseTimeout = const Duration(seconds: 30),
       networkLoader = null,
       _filePath = null,
       maximumFileBytes = null,
       sceneCache = null;

  /// Parses and displays UTF-8 SVG [bytes].
  const FastSvg.memory(
    Uint8List bytes, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
    this.compileOptions = const SvgCompileOptions(),
  }) : scene = null,
       _sourceString = null,
       _sourceBytes = bytes,
       _assetName = null,
       package = null,
       bundle = null,
       _networkUrl = null,
       headers = null,
       sourceCacheDirectory = null,
       maximumNetworkBytes = null,
       maximumSourceCacheBytes = null,
       responseTimeout = const Duration(seconds: 30),
       networkLoader = null,
       _filePath = null,
       maximumFileBytes = null,
       sceneCache = null;

  /// Loads and displays an SVG asset from [bundle] (or [DefaultAssetBundle]).
  ///
  /// Compiled scenes are automatically shared through [sceneCache] (defaulting
  /// to [FastSvgSceneCache.instance]) so repeated widgets share both the
  /// parsed [FastSvgScene] and cached raster textures.
  const FastSvg.asset(
    String assetName, {
    super.key,
    this.bundle,
    this.package,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.sceneCache,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
    this.compileOptions = const SvgCompileOptions(),
  }) : scene = null,
       _sourceString = null,
       _sourceBytes = null,
       _assetName = assetName,
       _networkUrl = null,
       headers = null,
       sourceCacheDirectory = null,
       maximumNetworkBytes = null,
       maximumSourceCacheBytes = null,
       responseTimeout = const Duration(seconds: 30),
       networkLoader = null,
       _filePath = null,
       maximumFileBytes = null;

  /// Fetches and displays a remote SVG over HTTP(S).
  ///
  /// Concurrent requests for the same URL and headers are coalesced and
  /// automatically cancelled when all requesting widgets unmount. Provide
  /// [sourceCacheDirectory] on native platforms to persist validated SVGs in a
  /// bounded LRU disk cache, or supply [networkLoader] to plug in a custom
  /// HTTP client.
  const FastSvg.network(
    String url, {
    super.key,
    this.headers,
    this.sourceCacheDirectory,
    this.maximumNetworkBytes,
    this.maximumSourceCacheBytes,
    this.responseTimeout = const Duration(seconds: 30),
    this.networkLoader,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.sceneCache,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
    this.compileOptions = const SvgCompileOptions(),
  }) : scene = null,
       _sourceString = null,
       _sourceBytes = null,
       _assetName = null,
       package = null,
       bundle = null,
       _networkUrl = url,
       _filePath = null,
       maximumFileBytes = null;

  /// Reads and displays a local SVG [file] on platforms with `dart:io`
  /// filesystem access.
  ///
  /// Cache entries are keyed by the file's resolved path, byte size, and
  /// last-modified timestamp, so on-disk edits are automatically detected
  /// without manual cache invalidation. On Web, reports an [UnsupportedError]
  /// to [errorBuilder].
  FastSvg.file(
    File file, {
    super.key,
    this.maximumFileBytes,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.palette,
    this.strokeWidthScale = 1.0,
    this.controller,
    this.animate = true,
    this.repeat = false,
    this.triggerActive = false,
    this.playbackSpeed = 1.0,
    this.onAnimationComplete,
    this.onTapNode,
    this.onReady,
    this.renderMode = FastSvgRenderMode.raster,
    this.rasterCache,
    this.imageCache,
    this.imageResolver,
    this.sceneCache,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
    this.placeholderBuilder,
    this.errorBuilder,
    this.compileOptions = const SvgCompileOptions(),
  }) : scene = null,
       _sourceString = null,
       _sourceBytes = null,
       _assetName = null,
       package = null,
       bundle = null,
       _networkUrl = null,
       headers = null,
       sourceCacheDirectory = null,
       maximumNetworkBytes = null,
       maximumSourceCacheBytes = null,
       responseTimeout = const Duration(seconds: 30),
       networkLoader = null,
       _filePath = file.path;

  /// Pre-loads and compiles an SVG asset into [sceneCache] (defaulting to
  /// [FastSvgSceneCache.instance]) so subsequent [FastSvg.asset] widgets render
  /// on frame 0 without placeholder flash.
  static Future<FastSvgScene> precacheAsset(
    String assetName, {
    AssetBundle? bundle,
    String? package,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    FastSvgSceneCache? sceneCache,
  }) {
    final key = _resolveAssetKey(assetName, package);
    return (sceneCache ?? FastSvgSceneCache.instance).loadAsset(
      bundle ?? rootBundle,
      key,
      compileOptions: compileOptions,
      cancelToken: cancelToken,
    );
  }

  /// Pre-fetches and compiles a remote SVG into [sceneCache] (defaulting to
  /// [FastSvgSceneCache.instance]).
  static Future<FastSvgScene> precacheNetwork(
    String url, {
    Map<String, String>? headers,
    String? sourceCacheDirectory,
    int? maximumNetworkBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? networkLoader,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    FastSvgSceneCache? sceneCache,
  }) {
    final uri = _parseNetworkUri(url);
    return (sceneCache ?? FastSvgSceneCache.instance).loadNetwork(
      uri,
      headers: headers,
      compileOptions: compileOptions,
      cancelToken: cancelToken,
      sourceCacheDirectory: sourceCacheDirectory,
      maximumBytes: maximumNetworkBytes,
      maximumSourceCacheBytes: maximumSourceCacheBytes,
      responseTimeout: responseTimeout,
      loader: networkLoader,
    );
  }

  /// Pre-reads and compiles a local SVG [file] into [sceneCache] (defaulting to
  /// [FastSvgSceneCache.instance]).
  static Future<FastSvgScene> precacheFile(
    File file, {
    int? maximumFileBytes,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    FastSvgSceneCache? sceneCache,
  }) => (sceneCache ?? FastSvgSceneCache.instance).loadFile(
    file.path,
    compileOptions: compileOptions,
    maximumBytes: maximumFileBytes,
    cancelToken: cancelToken,
  );

  static String _resolveAssetKey(String assetName, String? package) =>
      package == null ? assetName : 'packages/$package/$assetName';

  static Uri _parseNetworkUri(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      throw FastSvgNetworkException(
        Uri(path: url),
        'Invalid network URL: "$url"',
      );
    }
    return uri;
  }

  final FastSvgScene? scene;
  final String? _sourceString;
  final Uint8List? _sourceBytes;
  final String? _assetName;

  /// Optional package name for [FastSvg.asset], resolved as
  /// `packages/$package/$assetName`.
  final String? package;
  final AssetBundle? bundle;
  final String? _networkUrl;

  /// Optional HTTP headers for [FastSvg.network].
  final Map<String, String>? headers;

  /// Optional native directory for bounded LRU raw network disk caching.
  final String? sourceCacheDirectory;

  /// Optional maximum response payload size in bytes for [FastSvg.network].
  /// Defaults to `compileOptions.limits.maxSourceBytes`.
  final int? maximumNetworkBytes;

  /// Optional byte cap for [sourceCacheDirectory] on native platforms.
  final int? maximumSourceCacheBytes;

  /// Timeout waiting for response headers or data chunks in [FastSvg.network].
  final Duration responseTimeout;

  /// Optional custom byte loader for [FastSvg.network].
  final FastSvgNetworkByteLoader? networkLoader;

  final String? _filePath;

  /// Optional maximum file size in bytes for [FastSvg.file]. Defaults to
  /// `compileOptions.limits.maxSourceBytes`.
  final int? maximumFileBytes;

  /// Optional in-memory scene cache for `asset`, `network`, and `file` sources
  /// (defaults to [FastSvgSceneCache.instance]).
  final FastSvgSceneCache? sceneCache;
  final SvgCompileOptions compileOptions;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  /// Mirrors the SVG horizontally when [Directionality] is [TextDirection.rtl].
  final bool matchTextDirection;
  final Color? currentColor;
  final Color? tint;
  final Map<String, Color>? tokens;
  final FastSvgPalette? palette;
  final double strokeWidthScale;
  final FastSvgController? controller;

  /// Whether CSS `@keyframes` animations automatically play when present.
  ///
  /// Defaults to `true` (autoplay rules start immediately; host-triggered rules
  /// such as `[data-gesture="play"]` wait for [triggerActive] or
  /// `controller.play()`).
  final bool animate;

  /// Loops finite CSS animations when `true`.
  final bool repeat;

  /// Activates CSS animation rules gated on an external host trigger selector
  /// (such as `[data-gesture="play"]`) even without a [controller].
  final bool triggerActive;

  /// Playback speed multiplier (`1.0` = real-time) when no [controller] is
  /// provided.
  final double playbackSpeed;

  /// Invoked when a finite CSS `@keyframes` animation completes.
  final VoidCallback? onAnimationComplete;

  final ValueChanged<FastSvgHitResult>? onTapNode;

  /// Optional callback invoked once the SVG is parsed and ready to paint
  /// (after GPU texture upload in [FastSvgRenderMode.raster]).
  final VoidCallback? onReady;

  final FastSvgRenderMode renderMode;
  final FastSvgRasterCache? rasterCache;
  final FlutterVectorImageCache? imageCache;
  final FastSvgImageResolver? imageResolver;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  /// Optional widget rendered while an async source (`asset`, `network`, or
  /// `file`) is loading.
  final WidgetBuilder? placeholderBuilder;

  /// Optional widget rendered when loading or parsing fails, with a `retry`
  /// callback to reload the source.
  final FastSvgErrorBuilder? errorBuilder;

  String? get _resolvedAssetKey =>
      _assetName == null ? null : _resolveAssetKey(_assetName, package);

  bool get _needsAmbientBundle => _assetName != null && bundle == null;

  @override
  State<FastSvg> createState() => _FastSvgState();
}

class _FastSvgState extends State<FastSvg> {
  FastSvgScene? _resolvedScene;
  Object? _loadError;
  AssetBundle? _ambientBundle;
  FastSvgCancelToken? _cancelToken;
  int _loadGeneration = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Only resolve sources that do not depend on InheritedWidgets here.
    // DefaultAssetBundle.of(context) is deferred to didChangeDependencies().
    if (!widget._needsAmbientBundle) {
      _initialized = true;
      _syncScene();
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
      _syncScene();
    }
  }

  @override
  void didUpdateWidget(covariant FastSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sourceChanged =
        !identical(widget.scene, oldWidget.scene) ||
        widget._sourceString != oldWidget._sourceString ||
        !identical(widget._sourceBytes, oldWidget._sourceBytes) ||
        widget._resolvedAssetKey != oldWidget._resolvedAssetKey ||
        widget.bundle != oldWidget.bundle ||
        widget._networkUrl != oldWidget._networkUrl ||
        !mapEquals(widget.headers, oldWidget.headers) ||
        widget.sourceCacheDirectory != oldWidget.sourceCacheDirectory ||
        widget.maximumNetworkBytes != oldWidget.maximumNetworkBytes ||
        widget.maximumSourceCacheBytes != oldWidget.maximumSourceCacheBytes ||
        widget.responseTimeout != oldWidget.responseTimeout ||
        widget.networkLoader != oldWidget.networkLoader ||
        widget._filePath != oldWidget._filePath ||
        widget.maximumFileBytes != oldWidget.maximumFileBytes ||
        widget.compileOptions != oldWidget.compileOptions ||
        !identical(widget.sceneCache, oldWidget.sceneCache);
    if (sourceChanged) {
      if (widget._needsAmbientBundle) {
        _ambientBundle = DefaultAssetBundle.of(context);
      } else {
        _ambientBundle = null;
      }
      _syncScene();
    }
  }

  @override
  void dispose() {
    _cancelActiveLoad();
    super.dispose();
  }

  void _cancelActiveLoad() {
    _loadGeneration++;
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  void _retry() {
    _syncScene(forceReload: true);
    if (mounted) setState(() {});
  }

  void _handleSyncParse(FastSvgScene Function() parse) {
    try {
      _resolvedScene = parse();
      _loadError = null;
    } catch (error, stack) {
      _resolvedScene = null;
      _loadError = error;
      if (widget.errorBuilder == null) {
        Error.throwWithStackTrace(error, stack);
      }
    }
  }

  void _syncScene({bool forceReload = false}) {
    _cancelActiveLoad();
    _loadError = null;

    if (widget.scene != null) {
      _resolvedScene = widget.scene;
      return;
    }
    if (widget._sourceString != null) {
      _handleSyncParse(
        () => FastSvgDocument.parse(
          widget._sourceString!,
          options: widget.compileOptions,
        ),
      );
      return;
    }
    if (widget._sourceBytes != null) {
      _handleSyncParse(
        () => FastSvgDocument.parseBytes(
          widget._sourceBytes!,
          options: widget.compileOptions,
        ),
      );
      return;
    }

    final cache = widget.sceneCache ?? FastSvgSceneCache.instance;

    final assetKey = widget._resolvedAssetKey;
    if (assetKey != null) {
      final bundle = widget.bundle ?? _ambientBundle ?? rootBundle;
      if (!forceReload) {
        final hit = cache.peekAsset(
          bundle,
          assetKey,
          compileOptions: widget.compileOptions,
        );
        if (hit != null) {
          _resolvedScene = hit;
          return;
        }
      }
      _resolvedScene = null;
      final token = _cancelToken = FastSvgCancelToken();
      final gen = _loadGeneration;
      _attachAsyncLoad(
        cache.loadAsset(
          bundle,
          assetKey,
          compileOptions: widget.compileOptions,
          cancelToken: token,
          forceReload: forceReload,
        ),
        gen,
      );
      return;
    }

    final networkUrl = widget._networkUrl;
    if (networkUrl != null) {
      final Uri uri;
      try {
        uri = FastSvg._parseNetworkUri(networkUrl);
      } catch (error, stack) {
        _resolvedScene = null;
        _loadError = error;
        if (widget.errorBuilder == null) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'fastsvg',
              context: ErrorDescription('while parsing FastSvg.network URL'),
            ),
          );
        }
        return;
      }
      if (!forceReload) {
        final hit = cache.peekNetwork(
          uri,
          headers: widget.headers,
          compileOptions: widget.compileOptions,
          sourceCacheDirectory: widget.sourceCacheDirectory,
          maximumBytes: widget.maximumNetworkBytes,
          loader: widget.networkLoader,
        );
        if (hit != null) {
          _resolvedScene = hit;
          return;
        }
      }
      _resolvedScene = null;
      final token = _cancelToken = FastSvgCancelToken();
      final gen = _loadGeneration;
      _attachAsyncLoad(
        cache.loadNetwork(
          uri,
          headers: widget.headers,
          compileOptions: widget.compileOptions,
          cancelToken: token,
          sourceCacheDirectory: widget.sourceCacheDirectory,
          maximumBytes: widget.maximumNetworkBytes,
          maximumSourceCacheBytes: widget.maximumSourceCacheBytes,
          responseTimeout: widget.responseTimeout,
          loader: widget.networkLoader,
          forceReload: forceReload,
        ),
        gen,
      );
      return;
    }

    final filePath = widget._filePath;
    if (filePath != null) {
      _resolvedScene = null;
      final token = _cancelToken = FastSvgCancelToken();
      final gen = _loadGeneration;
      _attachAsyncLoad(
        cache.loadFile(
          filePath,
          compileOptions: widget.compileOptions,
          maximumBytes: widget.maximumFileBytes,
          cancelToken: token,
          forceReload: forceReload,
        ),
        gen,
      );
      return;
    }
  }

  void _attachAsyncLoad(Future<FastSvgScene> future, int gen) {
    future.then(
      (scene) {
        if (!mounted || gen != _loadGeneration) return;
        setState(() {
          _resolvedScene = scene;
          _loadError = null;
        });
      },
      onError: (Object error, StackTrace stack) {
        if (error is FastSvgNetworkCancelledException) return;
        if (!mounted || gen != _loadGeneration) return;
        setState(() {
          _resolvedScene = null;
          _loadError = error;
        });
        if (widget.errorBuilder == null) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'fastsvg',
              context: ErrorDescription('while loading FastSvg source'),
            ),
          );
        }
      },
    );
  }

  Map<String, Color32>? _convertTokens(Map<String, Color>? raw) {
    if (raw == null || raw.isEmpty) return null;
    return {
      for (final e in raw.entries)
        (e.key.startsWith('--') ? e.key : '--${e.key}'): Color32(
          e.value.toARGB32(),
        ),
    };
  }

  FastSvgDrawContext _buildDrawContext(
    Color32? currentColor32,
    Color32? tint32,
    Map<String, Color32>? tokens32, {
    Map<int, VectorImage>? resolvedImages,
  }) {
    final imgs = resolvedImages ?? const <int, VectorImage>{};
    final ctrl = widget.controller;
    if (ctrl != null) {
      return ctrl.toDrawContext(
        fallbackCurrentColor: currentColor32,
        fallbackTint: tint32,
        fallbackTokens: tokens32,
        fallbackPalette: widget.palette,
        fallbackStrokeWidthScale: widget.strokeWidthScale,
        resolvedImages: imgs,
      );
    }
    return FastSvgDrawContext(
      currentColor: currentColor32,
      tint: tint32,
      tokens: tokens32 ?? const {},
      palette: widget.palette,
      strokeWidthScale: widget.strokeWidthScale,
      resolvedImages: imgs,
    );
  }

  static _RenderFastSvg? _findRenderFastSvg(RenderObject? root) {
    RenderObject? cur = root;
    while (cur != null) {
      if (cur is _RenderFastSvg) return cur;
      if (cur is RenderObjectWithChildMixin<RenderObject>) {
        cur = cur.child;
      } else {
        return null;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final error = _loadError;
    if (error != null) {
      if (widget.errorBuilder case final builder?) {
        return builder(context, error, _retry);
      }
      return SizedBox(width: widget.width, height: widget.height);
    }

    final scene = _resolvedScene;
    if (scene == null) {
      if (widget.placeholderBuilder case final builder?) {
        return builder(context);
      }
      return SizedBox(width: widget.width, height: widget.height);
    }

    // Avoid InheritedWidget subscriptions when unnecessary.
    Color32? currentColor32;
    if (widget.currentColor case final explicit?) {
      currentColor32 = Color32(explicit.toARGB32());
    } else if (scene.usesCurrentColor) {
      final inherited = IconTheme.of(context).color;
      if (inherited != null) {
        currentColor32 = Color32(inherited.toARGB32());
      }
    }

    final tint32 = widget.tint == null
        ? null
        : Color32(widget.tint!.toARGB32());
    final tokens32 = _convertTokens(widget.tokens);
    final TextDirection? textDirection =
        widget.matchTextDirection || widget.alignment is! Alignment
        ? Directionality.maybeOf(context)
        : null;
    final Alignment resolvedAlignment;
    if (widget.alignment case final Alignment alreadyResolved) {
      resolvedAlignment = alreadyResolved;
    } else {
      resolvedAlignment = widget.alignment.resolve(textDirection);
    }
    final flipHorizontal =
        widget.matchTextDirection && textDirection == TextDirection.rtl;

    final dpr = View.maybeOf(context)?.devicePixelRatio ?? 1.0;
    final reducedMotion =
        scene.hasAnimations && MediaQuery.disableAnimationsOf(context);

    Widget leaf = _FastSvgLeaf(
      scene: scene,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: resolvedAlignment,
      flipHorizontal: flipHorizontal,
      currentColor: currentColor32,
      tint: tint32,
      tokens: tokens32,
      palette: widget.palette,
      strokeWidthScale: widget.strokeWidthScale,
      controller: widget.controller,
      animate: widget.animate,
      repeat: widget.repeat,
      triggerActive: widget.triggerActive,
      playbackSpeed: widget.playbackSpeed,
      reducedMotion: reducedMotion,
      onAnimationComplete: widget.onAnimationComplete,
      renderMode: widget.renderMode,
      devicePixelRatio: dpr,
      rasterCache: widget.rasterCache ?? FastSvgRasterCache.instance,
      imageCache: widget.imageCache ?? FlutterVectorImageCache.instance,
      imageResolver: widget.imageResolver,
      semanticsLabel: widget.excludeFromSemantics
          ? null
          : widget.semanticsLabel ?? scene.semanticsLabel,
      onReady: widget.onReady,
    );

    if (widget.onTapNode case final onTap?) {
      final paintWidget = leaf;
      leaf = Builder(
        builder: (ctx) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (details) {
              final box = ctx.findRenderObject() as RenderBox?;
              if (box == null || !box.hasSize) return;
              final size = box.size;
              if (size.isEmpty || scene.width <= 0 || scene.height <= 0) {
                return;
              }
              final fitted = applyBoxFit(
                widget.fit,
                Size(scene.width, scene.height),
                size,
              );
              final dstRect = resolvedAlignment.inscribe(
                fitted.destination,
                Offset.zero & size,
              );
              final local = details.localPosition;
              final hitX = flipHorizontal
                  ? dstRect.left + dstRect.right - local.dx
                  : local.dx;
              final renderSvg = _findRenderFastSvg(box);
              final resolvedImgs =
                  renderSvg?._resolvedGpuImages.isNotEmpty == true
                  ? renderSvg!._resolvedGpuImages
                  : renderSvg?._resolvedPixelImages;
              final drawCtx = _buildDrawContext(
                currentColor32,
                tint32,
                tokens32,
                resolvedImages: resolvedImgs,
              );
              final hit = scene.hitTest(
                Offset2D(hitX, local.dy),
                viewport: Rect2D.fromLTRB(
                  dstRect.left,
                  dstRect.top,
                  dstRect.right,
                  dstRect.bottom,
                ),
                context: drawCtx,
              );
              if (hit != null) onTap(hit);
            },
            child: paintWidget,
          );
        },
      );
    }

    return leaf;
  }
}

final class _FastSvgLeaf extends LeafRenderObjectWidget {
  const _FastSvgLeaf({
    required this.scene,
    required this.width,
    required this.height,
    required this.fit,
    required this.alignment,
    required this.flipHorizontal,
    required this.currentColor,
    required this.tint,
    required this.tokens,
    required this.palette,
    required this.strokeWidthScale,
    required this.controller,
    required this.animate,
    required this.repeat,
    required this.triggerActive,
    required this.playbackSpeed,
    required this.reducedMotion,
    required this.onAnimationComplete,
    required this.renderMode,
    required this.devicePixelRatio,
    required this.rasterCache,
    required this.imageCache,
    required this.imageResolver,
    required this.semanticsLabel,
    required this.onReady,
  });

  final FastSvgScene scene;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final bool flipHorizontal;
  final Color32? currentColor;
  final Color32? tint;
  final Map<String, Color32>? tokens;
  final FastSvgPalette? palette;
  final double strokeWidthScale;
  final FastSvgController? controller;
  final bool animate;
  final bool repeat;
  final bool triggerActive;
  final double playbackSpeed;
  final bool reducedMotion;
  final VoidCallback? onAnimationComplete;
  final FastSvgRenderMode renderMode;
  final double devicePixelRatio;
  final FastSvgRasterCache rasterCache;
  final FlutterVectorImageCache imageCache;
  final FastSvgImageResolver? imageResolver;
  final String? semanticsLabel;
  final VoidCallback? onReady;

  @override
  _RenderFastSvg createRenderObject(BuildContext context) {
    return _RenderFastSvg(
      scene: scene,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      flipHorizontal: flipHorizontal,
      currentColor: currentColor,
      tint: tint,
      tokens: tokens,
      palette: palette,
      strokeWidthScale: strokeWidthScale,
      controller: controller,
      animate: animate,
      repeat: repeat,
      triggerActive: triggerActive,
      playbackSpeed: playbackSpeed,
      reducedMotion: reducedMotion,
      onAnimationComplete: onAnimationComplete,
      renderMode: renderMode,
      devicePixelRatio: devicePixelRatio,
      rasterCache: rasterCache,
      imageCache: imageCache,
      imageResolver: imageResolver,
      semanticsLabel: semanticsLabel,
      onReady: onReady,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderFastSvg renderObject,
  ) {
    renderObject.updateProps(
      scene: scene,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      flipHorizontal: flipHorizontal,
      currentColor: currentColor,
      tint: tint,
      tokens: tokens,
      palette: palette,
      strokeWidthScale: strokeWidthScale,
      controller: controller,
      animate: animate,
      repeat: repeat,
      triggerActive: triggerActive,
      playbackSpeed: playbackSpeed,
      reducedMotion: reducedMotion,
      onAnimationComplete: onAnimationComplete,
      renderMode: renderMode,
      devicePixelRatio: devicePixelRatio,
      rasterCache: rasterCache,
      imageCache: imageCache,
      imageResolver: imageResolver,
      semanticsLabel: semanticsLabel,
      onReady: onReady,
    );
  }
}

final class _RenderFastSvg extends RenderBox {
  _RenderFastSvg({
    required FastSvgScene scene,
    required double? width,
    required double? height,
    required BoxFit fit,
    required Alignment alignment,
    required bool flipHorizontal,
    required Color32? currentColor,
    required Color32? tint,
    required Map<String, Color32>? tokens,
    required FastSvgPalette? palette,
    required double strokeWidthScale,
    required FastSvgController? controller,
    required bool animate,
    required bool repeat,
    required bool triggerActive,
    required double playbackSpeed,
    required bool reducedMotion,
    required VoidCallback? onAnimationComplete,
    required FastSvgRenderMode renderMode,
    required double devicePixelRatio,
    required FastSvgRasterCache rasterCache,
    required FlutterVectorImageCache imageCache,
    required FastSvgImageResolver? imageResolver,
    required String? semanticsLabel,
    required VoidCallback? onReady,
  }) : _scene = scene,
       _width = width,
       _height = height,
       _fit = fit,
       _alignment = alignment,
       _flipHorizontal = flipHorizontal,
       _currentColor = currentColor,
       _tint = tint,
       _tokens = tokens,
       _palette = palette,
       _strokeWidthScale = strokeWidthScale,
       _controller = controller,
       _animate = animate,
       _repeat = repeat,
       _triggerActive = triggerActive,
       _playbackSpeed = playbackSpeed,
       _reducedMotion = reducedMotion,
       _onAnimationComplete = onAnimationComplete,
       _renderMode = renderMode,
       _devicePixelRatio = devicePixelRatio,
       _rasterCache = rasterCache,
       _imageCache = imageCache,
       _imageResolver = imageResolver,
       _semanticsLabel = semanticsLabel,
       _onReady = onReady;

  static final ui.Paint _sharedImagePaint = ui.Paint()
    ..filterQuality = ui.FilterQuality.medium
    ..isAntiAlias = true;

  FastSvgScene _scene;
  double? _width;
  double? _height;
  BoxFit _fit;
  Alignment _alignment;
  bool _flipHorizontal;
  Color32? _currentColor;
  Color32? _tint;
  Map<String, Color32>? _tokens;
  FastSvgPalette? _palette;
  double _strokeWidthScale;
  FastSvgController? _controller;
  bool _animate;
  bool _repeat;
  bool _triggerActive;
  double _playbackSpeed;
  bool _reducedMotion;
  VoidCallback? _onAnimationComplete;
  FastSvgRenderMode _renderMode;
  double _devicePixelRatio;
  FastSvgRasterCache _rasterCache;
  FlutterVectorImageCache _imageCache;
  FastSvgImageResolver? _imageResolver;
  String? _semanticsLabel;
  VoidCallback? _onReady;

  Rect _dstRect = Rect.zero;
  FastSvgRasterHandle? _activeHandle;
  _VectorDisplayListHandle? _activeDisplayList;
  _VectorDisplayListKey? _lastVectorKey;
  int _sameVectorKeyPaints = 0;
  int _requestedW = 0;
  int _requestedH = 0;
  int? _requestedColor;
  FastSvgScene? _requestedScene;
  FastSvgRasterCache? _requestedRasterCache;
  Map<int, PixelVectorImage>? _requestedPixelImages;
  int _requestGen = 0;
  bool _readySignaled = false;

  // Embedded/external <image> resolution state.
  int _imageGen = 0;
  FastSvgScene? _resolvedImagesScene;
  bool _resolvedImagesForRaster = false;
  FlutterVectorImageCache? _resolvedImageCache;
  FastSvgImageResolver? _resolvedImageResolver;
  bool _imagesResolved = true;
  final Map<int, VectorImage> _resolvedGpuImages = <int, VectorImage>{};
  final List<FlutterVectorImageHandle> _pinnedImageHandles =
      <FlutterVectorImageHandle>[];
  Map<int, PixelVectorImage>? _resolvedPixelImages;

  // CSS @keyframes playback state (zero widget rebuilds per frame).
  Ticker? _ticker;
  Duration _lastTickElapsed = Duration.zero;
  Duration? _localAnimTime;
  bool _localAnimFinished = false;
  int _seenPlayEpoch = -1;
  int _seenCompletionEpoch = 0;

  bool get _reducedMotionBlocksAnimation =>
      _reducedMotion && _scene.disablesAnimationsOnReducedMotion;

  Duration? get _effectiveAnimationTime {
    if (!_scene.hasAnimations || _reducedMotionBlocksAnimation) return null;
    if (_controller case final ctrl?) {
      if (ctrl.animationTime != null) return ctrl.animationTime;
    }
    return _localAnimTime;
  }

  bool get _effectiveTriggerActive =>
      (_controller?.isTriggerActive ?? false) || _triggerActive;

  bool get _isAnimatingNow => _effectiveAnimationTime != null;

  bool get _hasDynamicStyle =>
      _controller != null ||
      _tokens != null ||
      _palette != null ||
      _strokeWidthScale != 1.0 ||
      _isAnimatingNow;

  bool get _usesRaster =>
      _renderMode == FastSvgRenderMode.raster && !_hasDynamicStyle;

  void updateProps({
    required FastSvgScene scene,
    required double? width,
    required double? height,
    required BoxFit fit,
    required Alignment alignment,
    required bool flipHorizontal,
    required Color32? currentColor,
    required Color32? tint,
    required Map<String, Color32>? tokens,
    required FastSvgPalette? palette,
    required double strokeWidthScale,
    required FastSvgController? controller,
    required bool animate,
    required bool repeat,
    required bool triggerActive,
    required double playbackSpeed,
    required bool reducedMotion,
    required VoidCallback? onAnimationComplete,
    required FastSvgRenderMode renderMode,
    required double devicePixelRatio,
    required FastSvgRasterCache rasterCache,
    required FlutterVectorImageCache imageCache,
    required FastSvgImageResolver? imageResolver,
    required String? semanticsLabel,
    required VoidCallback? onReady,
  }) {
    final layoutChanged =
        !identical(_scene, scene) || _width != width || _height != height;
    final paintChanged =
        layoutChanged ||
        _fit != fit ||
        _alignment != alignment ||
        _flipHorizontal != flipHorizontal ||
        _currentColor != currentColor ||
        _tint != tint ||
        _tokens != tokens ||
        _palette != palette ||
        _strokeWidthScale != strokeWidthScale ||
        !identical(_controller, controller) ||
        _animate != animate ||
        _repeat != repeat ||
        _triggerActive != triggerActive ||
        _playbackSpeed != playbackSpeed ||
        _reducedMotion != reducedMotion ||
        _renderMode != renderMode ||
        _devicePixelRatio != devicePixelRatio ||
        !identical(_rasterCache, rasterCache) ||
        !identical(_imageCache, imageCache) ||
        _imageResolver != imageResolver;
    final semanticsChanged = _semanticsLabel != semanticsLabel;
    final wasUsesRaster = _usesRaster;
    final oldScene = _scene;
    final oldImageCache = _imageCache;
    final oldImageResolver = _imageResolver;

    final oldTriggerActive = _triggerActive;
    final oldAnimate = _animate;
    final oldReducedMotion = _reducedMotion;
    final controllerChanged = !identical(_controller, controller);

    if (controllerChanged) {
      if (attached) {
        _controller?.removeListener(_onControllerTick);
        _controller?.unregisterAnimationClient(this);
      }
      _controller = controller;
      _seenPlayEpoch = -1;
      _seenCompletionEpoch = controller?.completionEpoch ?? 0;
      if (attached) {
        _controller?.registerAnimationClient(this, _animationBounds);
        _controller?.addListener(_onControllerTick);
      }
    }

    if (!identical(_scene, scene)) {
      _readySignaled = false;
      _localAnimTime = null;
      _localAnimFinished = false;
    }

    _scene = scene;
    _width = width;
    _height = height;
    _fit = fit;
    _alignment = alignment;
    _flipHorizontal = flipHorizontal;
    _currentColor = currentColor;
    _tint = tint;
    _tokens = tokens;
    _palette = palette;
    _strokeWidthScale = strokeWidthScale;
    _animate = animate;
    _repeat = repeat;
    _triggerActive = triggerActive;
    _playbackSpeed = playbackSpeed;
    _reducedMotion = reducedMotion;
    _onAnimationComplete = onAnimationComplete;
    _renderMode = renderMode;

    if (controllerChanged ||
        !identical(oldScene, _scene) ||
        oldTriggerActive != _triggerActive ||
        oldAnimate != _animate ||
        oldReducedMotion != _reducedMotion) {
      if (_triggerActive && !oldTriggerActive) {
        _localAnimTime = null;
        _localAnimFinished = false;
      }
      if (attached) _syncAnimationTicker();
    }
    _devicePixelRatio = devicePixelRatio;
    _rasterCache = rasterCache;
    _imageCache = imageCache;
    _imageResolver = imageResolver;
    _semanticsLabel = semanticsLabel;
    _onReady = onReady;

    final imagesNeedResync =
        !identical(oldScene, _scene) ||
        wasUsesRaster != _usesRaster ||
        !identical(oldImageCache, _imageCache) ||
        oldImageResolver != _imageResolver;

    if (!_usesRaster && _activeHandle != null) {
      _releaseHandle();
    }
    if (_usesRaster && _activeDisplayList != null) {
      _releaseDisplayList();
    }
    if (imagesNeedResync && attached) {
      _syncResolvedImages();
    }

    if (layoutChanged) {
      markNeedsLayout();
    } else if (paintChanged) {
      if (hasSize) {
        _recomputeDstRect();
        if (_usesRaster) {
          if (_imagesResolved) _syncRasterHandle();
        } else if (_imagesResolved) {
          _notifyReadyOnce();
        }
      }
      markNeedsPaint();
    }
    if (semanticsChanged) {
      markNeedsSemanticsUpdate();
    }
  }

  void _onControllerTick() {
    final controller = _controller;
    if (controller != null &&
        controller.completionEpoch != _seenCompletionEpoch) {
      _seenCompletionEpoch = controller.completionEpoch;
      final callback = _onAnimationComplete;
      if (callback != null &&
          _scene.hasAnimations &&
          !_reducedMotionBlocksAnimation) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (attached) callback();
        });
      }
    }
    if (_controller case final ctrl? when ctrl.playEpoch != _seenPlayEpoch) {
      _localAnimTime = null;
      _localAnimFinished = false;
    }
    _syncAnimationTicker();
    markNeedsPaint();
  }

  bool _sceneHasForwardsFill(bool triggerActive) {
    for (final binding in _scene.animations) {
      for (final track in binding.tracks) {
        final cond = track.hostCondition;
        if (cond != null && !triggerActive) continue;
        if (track.fillMode == CssAnimationFillMode.forwards ||
            track.fillMode == CssAnimationFillMode.both) {
          return true;
        }
      }
    }
    return false;
  }

  FastSvgAnimationBounds? _animationBounds() {
    if (!attached || !_scene.hasAnimations || _reducedMotionBlocksAnimation) {
      return null;
    }
    final triggered = _effectiveTriggerActive;
    final infinite = _scene.hasInfiniteAnimations(triggerActive: triggered);
    final duration = infinite
        ? null
        : _scene.animationDuration(triggerActive: triggered);
    if (!infinite && duration == null) return null;
    return (
      duration: duration,
      infinite: infinite,
      forwards: _sceneHasForwardsFill(triggered),
      repeat: _repeat,
    );
  }

  void _syncAnimationTicker() {
    if (!attached || !_scene.hasAnimations || _reducedMotionBlocksAnimation) {
      _stopTicker();
      return;
    }

    final ctrl = _controller;
    if (ctrl != null) {
      if (ctrl.isPlaying) {
        final restarted = ctrl.playEpoch != _seenPlayEpoch;
        _seenPlayEpoch = ctrl.playEpoch;
        if (restarted) {
          _stopTicker();
        }
        _startTicker();
        return;
      }
      // If controller is idle and widget has autoplay animations, allow them
      // to run only when controller hasn't explicitly paused/seeked.
      if (ctrl.animationTime != null || ctrl.playEpoch > 0 || !_animate) {
        _stopTicker();
        return;
      }
    }

    if (!_animate) {
      _stopTicker();
      _localAnimTime = null;
      return;
    }

    final hasRunnable =
        _scene.hasAutoplayAnimations ||
        (_triggerActive && _scene.hasTriggeredAnimations);
    if (!hasRunnable || _localAnimFinished) {
      _stopTicker();
      return;
    }

    _localAnimTime ??= Duration.zero;
    _startTicker();
  }

  void _startTicker() {
    final existing = _ticker;
    if (existing != null && existing.isActive) return;
    _lastTickElapsed = Duration.zero;
    (_ticker ??= Ticker(_onAnimationFrameTick)).start();
  }

  void _stopTicker() {
    final existing = _ticker;
    if (existing != null && existing.isActive) {
      existing.stop();
    }
    _lastTickElapsed = Duration.zero;
  }

  void _onAnimationFrameTick(Duration elapsed) {
    if (!attached || !_scene.hasAnimations || _reducedMotionBlocksAnimation) {
      _stopTicker();
      return;
    }
    final dtRawUs = elapsed.inMicroseconds - _lastTickElapsed.inMicroseconds;
    _lastTickElapsed = elapsed;
    final ctrl = _controller;
    final speed = ctrl?.playbackSpeed ?? _playbackSpeed;
    final dtUs = dtRawUs > 0 ? (dtRawUs * speed).round() : 0;

    final usingController = ctrl != null && ctrl.isPlaying;
    if (usingController &&
        !ctrl.claimAnimationFrame(
          SchedulerBinding.instance.currentFrameTimeStamp,
        )) {
      return;
    }
    final current = usingController
        ? (ctrl.animationTime ?? Duration.zero)
        : (_localAnimTime ?? Duration.zero);
    var next = Duration(microseconds: current.inMicroseconds + dtUs);

    final bounds = usingController ? ctrl.animationBounds : _animationBounds();
    final finiteDur = bounds?.infinite == true ? null : bounds?.duration;
    final shouldRepeat = bounds?.repeat ?? false;

    if (finiteDur != null && next >= finiteDur) {
      if (shouldRepeat && finiteDur.inMicroseconds > 0) {
        next = Duration(
          microseconds: next.inMicroseconds % finiteDur.inMicroseconds,
        );
      } else {
        final keepFinal = bounds?.forwards ?? false;
        final finalTime = keepFinal ? finiteDur : null;
        if (usingController) {
          ctrl.advanceAnimationFrame(finalTime, stillPlaying: false);
        } else {
          _localAnimTime = finalTime;
          _localAnimFinished = true;
        }
        _stopTicker();
        if (finalTime == null && _usesRaster && hasSize && _imagesResolved) {
          _syncRasterHandle();
        }
        markNeedsPaint();
        if (!usingController) _onAnimationComplete?.call();
        return;
      }
    }

    if (usingController) {
      ctrl.advanceAnimationFrame(next, stillPlaying: true);
    } else {
      _localAnimTime = next;
    }
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _seenCompletionEpoch = _controller?.completionEpoch ?? 0;
    _controller?.registerAnimationClient(this, _animationBounds);
    _controller?.addListener(_onControllerTick);
    _syncAnimationTicker();
    _syncResolvedImages();
    if (hasSize && _usesRaster && _imagesResolved) {
      _syncRasterHandle();
    }
  }

  @override
  void detach() {
    _stopTicker();
    _ticker?.dispose();
    _ticker = null;
    _controller?.removeListener(_onControllerTick);
    _controller?.unregisterAnimationClient(this);
    _requestGen++;
    _releaseHandle();
    _releaseDisplayList();
    _releaseResolvedImages();
    super.detach();
  }

  void _releaseDisplayList() {
    _activeDisplayList?.unpin();
    _activeDisplayList = null;
    _lastVectorKey = null;
    _sameVectorKeyPaints = 0;
  }

  void _swapDisplayList(_VectorDisplayListHandle next) {
    if (identical(_activeDisplayList, next)) return;
    next.pin();
    _activeDisplayList?.unpin();
    _activeDisplayList = next;
  }

  void _releaseResolvedImages() {
    _imageGen++;
    for (final h in _pinnedImageHandles) {
      h.unpin();
    }
    _pinnedImageHandles.clear();
    _resolvedGpuImages.clear();
    _resolvedPixelImages = null;
    _resolvedImagesScene = null;
    _resolvedImageCache = null;
    _resolvedImageResolver = null;
    _imagesResolved = true;
  }

  bool _needsRootPixelDecode(FastSvgScene scene) {
    if (!scene.hasRasterImages) return false;
    const native = NativeVectorImageDecoder();
    for (final asset in scene.images) {
      if (asset.isExternal) return _imageResolver != null;
      final bytes = asset.encodedBytes;
      if (bytes == null) continue;
      if (!native.isSupported) return true;
      final fmt = VectorImageDecoder.sniff(bytes);
      // Native C11 stb_image handles PNG/JPEG/BMP/GIF directly inside workers;
      // route WebP or unknown formats through Flutter's platform codec.
      if (fmt == EncodedImageFormat.webp || fmt == EncodedImageFormat.unknown) {
        return true;
      }
    }
    return false;
  }

  void _syncResolvedImages() {
    final scene = _scene;
    final forRaster = _usesRaster;
    if (identical(_resolvedImagesScene, scene) &&
        _resolvedImagesForRaster == forRaster &&
        identical(_resolvedImageCache, _imageCache) &&
        _resolvedImageResolver == _imageResolver) {
      return;
    }
    _releaseResolvedImages();
    _resolvedImagesScene = scene;
    _resolvedImagesForRaster = forRaster;
    _resolvedImageCache = _imageCache;
    _resolvedImageResolver = _imageResolver;

    if (!scene.hasRasterImages) {
      _imagesResolved = true;
      return;
    }
    if (forRaster && !_needsRootPixelDecode(scene)) {
      _imagesResolved = true;
      return;
    }

    _imagesResolved = false;
    final gen = ++_imageGen;
    unawaited(_resolveImagesAsync(scene, forRaster, gen));
  }

  Future<void> _resolveImagesAsync(
    FastSvgScene scene,
    bool forRaster,
    int gen,
  ) async {
    final opts = ImageDecodeOptions(
      maxDimension: scene.limits.maxImageDimension,
      maxPixels: scene.limits.maxImagePixels,
    );
    final cache = _imageCache;
    final resolver = _imageResolver;

    final handles = <FlutterVectorImageHandle>[];
    final gpuMap = <int, VectorImage>{};
    final pxMap = <int, PixelVectorImage>{};
    var committed = false;

    try {
      for (var i = 0; i < scene.images.length; i++) {
        if (!attached || gen != _imageGen) return;
        final asset = scene.images[i];
        if (asset.embeddedScene != null) continue;
        try {
          Uint8List? bytes = asset.encodedBytes;
          VectorImage? directImg;
          if (asset.isExternal) {
            if (resolver == null) continue;
            final resolved = await resolver(asset.href);
            if (!attached || gen != _imageGen) return;
            if (resolved is Uint8List) {
              bytes = resolved;
            } else if (resolved is VectorImage) {
              directImg = resolved;
            } else {
              continue;
            }
          }

          if (forRaster) {
            if (directImg is PixelVectorImage) {
              pxMap[i] = directImg;
            } else if (directImg is FlutterVectorImage) {
              pxMap[i] = await directImg.toPixelVectorImage();
            } else if (bytes != null) {
              final px = await cache.decodePixels(bytes, options: opts);
              if (px != null) pxMap[i] = px;
            }
          } else {
            if (directImg is PixelVectorImage) {
              final handle = await cache.prepareGpu(directImg);
              if (!attached || gen != _imageGen) return;
              if (!handle.isDisposed) {
                handle.pin();
                handles.add(handle);
                gpuMap[i] = handle.vectorImage;
              } else {
                gpuMap[i] = directImg;
              }
            } else if (directImg != null) {
              gpuMap[i] = directImg;
            } else if (bytes != null) {
              final handle = await cache.decodeGpu(bytes, options: opts);
              if (!attached || gen != _imageGen) return;
              if (handle != null && !handle.isDisposed) {
                handle.pin();
                handles.add(handle);
                gpuMap[i] = handle.vectorImage;
              }
            }
          }
        } catch (error, stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'fastsvg',
              context: ErrorDescription(
                'while resolving <image href="${asset.href}">',
              ),
            ),
          );
        }
      }

      if (!attached || gen != _imageGen) return;
      _pinnedImageHandles.addAll(handles);
      committed = true;
      _resolvedGpuImages.addAll(gpuMap);
      _resolvedPixelImages = pxMap.isEmpty ? null : pxMap;
      _imagesResolved = true;
      if (_usesRaster && hasSize) {
        _syncRasterHandle();
      } else {
        markNeedsPaint();
        _notifyReadyOnce();
      }
    } finally {
      if (!committed) {
        for (final h in handles) {
          h.unpin();
        }
      }
    }
  }

  void _releaseHandle() {
    _activeHandle?.unpin();
    _activeHandle = null;
    _requestedScene = null;
    _requestedRasterCache = null;
    _requestedPixelImages = null;
    _requestedW = 0;
    _requestedH = 0;
    _requestedColor = null;
  }

  void _swapHandle(FastSvgRasterHandle next) {
    if (identical(_activeHandle, next)) return;
    next.pin();
    _activeHandle?.unpin();
    _activeHandle = next;
  }

  void _notifyReadyOnce() {
    if (_readySignaled) return;
    _readySignaled = true;
    final cb = _onReady;
    if (cb == null) return;
    try {
      final binding = SchedulerBinding.instance;
      if (binding.schedulerPhase == SchedulerPhase.idle ||
          binding.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
        cb();
        return;
      }
      binding.addPostFrameCallback((_) {
        if (attached) _onReady?.call();
      });
    } catch (_) {
      cb();
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return constraints.constrain(
      Size(_width ?? _scene.width, _height ?? _scene.height),
    );
  }

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    _recomputeDstRect();
    if (_usesRaster) {
      if (_imagesResolved) _syncRasterHandle();
    } else if (_imagesResolved) {
      _notifyReadyOnce();
    }
  }

  void _recomputeDstRect() {
    if (size.isEmpty || _scene.width <= 0 || _scene.height <= 0) {
      _dstRect = Rect.zero;
      return;
    }
    final fitted = applyBoxFit(_fit, Size(_scene.width, _scene.height), size);
    _dstRect = _alignment.inscribe(fitted.destination, Offset.zero & size);
  }

  void _syncRasterHandle() {
    if (_dstRect.isEmpty || _scene.width <= 0 || _scene.height <= 0) {
      _notifyReadyOnce();
      return;
    }
    final effectiveColor = _scene.usesCurrentColor ? _currentColor : null;
    final effectiveArgb = effectiveColor?.argb;
    final (pw, ph) = _rasterCache.quantizeSize(
      _scene,
      _dstRect.width,
      _dstRect.height,
      _devicePixelRatio,
      currentColorArgb: effectiveArgb,
    );

    if (identical(_requestedScene, _scene) &&
        identical(_requestedRasterCache, _rasterCache) &&
        identical(_requestedPixelImages, _resolvedPixelImages) &&
        _requestedW == pw &&
        _requestedH == ph &&
        _requestedColor == effectiveArgb &&
        _activeHandle != null &&
        !_activeHandle!.isDisposed) {
      _notifyReadyOnce();
      return;
    }

    _requestedScene = _scene;
    _requestedRasterCache = _rasterCache;
    _requestedPixelImages = _resolvedPixelImages;
    _requestedW = pw;
    _requestedH = ph;
    _requestedColor = effectiveArgb;
    final gen = ++_requestGen;

    final hit = _rasterCache.obtain(
      _scene,
      width: pw,
      height: ph,
      currentColor: effectiveColor,
      resolvedImages: _resolvedPixelImages,
      onReady: (handle) {
        if (!attached || gen != _requestGen || handle.isDisposed) return;
        _swapHandle(handle);
        markNeedsPaint();
        _notifyReadyOnce();
      },
    );
    if (hit != null && !hit.isDisposed) {
      _swapHandle(hit);
      _notifyReadyOnce();
    }
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final label = _semanticsLabel;
    if (label != null) {
      config
        ..isImage = true
        ..label = label
        ..textDirection = TextDirection.ltr;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_dstRect.isEmpty || _scene.width <= 0 || _scene.height <= 0) return;
    final canvas = context.canvas;
    final dst = _dstRect.shift(offset);
    final needsClip =
        dst.left < offset.dx - 0.01 ||
        dst.top < offset.dy - 0.01 ||
        dst.right > offset.dx + size.width + 0.01 ||
        dst.bottom > offset.dy + size.height + 0.01;

    if (_flipHorizontal) {
      canvas.save();
      if (needsClip) {
        canvas.clipRect(offset & size);
      }
      canvas.translate(dst.left + dst.right, 0.0);
      canvas.scale(-1.0, 1.0);
      try {
        _paintBody(canvas, offset, dst, false);
      } finally {
        canvas.restore();
      }
      return;
    }

    _paintBody(canvas, offset, dst, needsClip);
  }

  void _paintBody(ui.Canvas canvas, Offset offset, Rect dst, bool needsClip) {
    if (_usesRaster) {
      final handle = _activeHandle;
      if (handle == null || handle.isDisposed) return;
      final src = Rect.fromLTWH(
        0,
        0,
        handle.width.toDouble(),
        handle.height.toDouble(),
      );
      final paint = _tint == null
          ? _sharedImagePaint
          : (ui.Paint()
              ..filterQuality = ui.FilterQuality.medium
              ..isAntiAlias = true
              ..colorFilter = ui.ColorFilter.mode(
                ui.Color(_tint!.argb),
                ui.BlendMode.srcIn,
              ));
      if (needsClip) {
        canvas.save();
        canvas.clipRect(offset & size);
        canvas.drawImageRect(handle.image, src, dst, paint);
        canvas.restore();
      } else {
        canvas.drawImageRect(handle.image, src, dst, paint);
      }
      return;
    }

    // Build a resolution-independent key for the shared retained DisplayList
    // cache. Non-scaling strokes and non-uniform aspect ratios (e.g. BoxFit.fill
    // with preserveAspectRatio) depend on quantized viewport dimensions.
    final nonUniformScale =
        _scene.width > 0 &&
        _scene.height > 0 &&
        ((dst.width / _scene.width) - (dst.height / _scene.height)).abs() >
            1e-4;
    final viewportDependent = _scene.hasNonScalingStroke || nonUniformScale;
    final nsW = viewportDependent ? (dst.width * 4.0).round() : 0;
    final nsH = viewportDependent ? (dst.height * 4.0).round() : 0;
    final ctrl = _controller;
    final ctrlRev = ctrl?.revision ?? 0;
    final effectiveCurArgb = _scene.usesCurrentColor
        ? (ctrl?.currentColor?.toARGB32() ?? _currentColor?.argb)
        : null;
    final effectiveTintArgb = ctrl?.tint?.toARGB32() ?? _tint?.argb;
    final effectiveStrokeScale = (ctrl != null && ctrl.strokeWidthScale != 1.0)
        ? ctrl.strokeWidthScale
        : _strokeWidthScale;
    final effectivePalette = ctrl?.palette ?? _palette;

    var imgHash = 0;
    if (_resolvedGpuImages.isNotEmpty) {
      imgHash = _resolvedGpuImages.length;
      for (final e in _resolvedGpuImages.entries) {
        imgHash ^= Object.hash(e.key, identityHashCode(e.value));
      }
    }

    final key = _VectorDisplayListKey(
      scene: _scene,
      currentColorArgb: effectiveCurArgb,
      tintArgb: effectiveTintArgb,
      tokens: _tokens,
      palette: effectivePalette,
      strokeWidthScale: effectiveStrokeScale,
      resolvedImagesHash: imgHash,
      controller: ctrl,
      controllerRevision: ctrlRev,
      nonScalingW: nsW,
      nonScalingH: nsH,
    );

    final dlCache = _VectorDisplayListCache.instance;
    final animating = _isAnimatingNow;
    final canCache = _imagesResolved && !animating;

    // Fast path: 1-call replay of an already-recorded pure vector DisplayList
    // (resolution-independent Impeller/Skia ui.Picture — crisp at any zoom).
    if (canCache) {
      final hit = dlCache.lookup(key);
      if (hit != null && !hit.isDisposed) {
        _swapDisplayList(hit);
        _lastVectorKey = key;
        _sameVectorKeyPaints = 2;
        _paintDisplayList(
          canvas,
          offset,
          dst,
          needsClip,
          hit,
          viewportDependent,
        );
        return;
      }
    }

    // Two-paint promotion: paint #1 streams directly (zero PictureRecorder
    // overhead on S6 cold launch or 120fps per-frame controller animations);
    // paint #2+ records once into the shared bounded DisplayList LRU cache.
    final shouldRecord =
        canCache && _lastVectorKey == key && _sameVectorKeyPaints >= 1;
    if (_lastVectorKey == key) {
      _sameVectorKeyPaints++;
    } else {
      _lastVectorKey = key;
      _sameVectorKeyPaints = 1;
    }

    final animTime = _effectiveAnimationTime;
    final animTrigger = _effectiveTriggerActive;
    final baseCtx = ctrl != null
        ? ctrl.toDrawContext(
            fallbackCurrentColor: _currentColor,
            fallbackTint: _tint,
            fallbackTokens: _tokens,
            fallbackPalette: _palette,
            fallbackStrokeWidthScale: _strokeWidthScale,
            fallbackAnimationTime: animTime,
            fallbackTriggerActive: animTrigger,
            reducedMotion: _reducedMotion,
          )
        : FastSvgDrawContext(
            currentColor: _currentColor,
            tint: _tint,
            tokens: _tokens ?? const {},
            palette: _palette,
            strokeWidthScale: _strokeWidthScale,
            animationTime: animTime,
            triggerActive: animTrigger,
            reducedMotion: _reducedMotion,
          );
    final drawCtx = _resolvedGpuImages.isEmpty
        ? baseCtx
        : FastSvgDrawContext(
            currentColor: baseCtx.currentColor,
            tint: baseCtx.tint,
            tokens: baseCtx.tokens,
            idOverrides: baseCtx.idOverrides,
            classOverrides: baseCtx.classOverrides,
            palette: baseCtx.palette,
            strokeWidthScale: baseCtx.strokeWidthScale,
            resolvedImages: _resolvedGpuImages,
            animationTime: baseCtx.animationTime,
            triggerActive: baseCtx.triggerActive,
            reducedMotion: baseCtx.reducedMotion,
          );

    if (shouldRecord) {
      var hadPendingImage = false;
      final recW = viewportDependent ? dst.width : _scene.width;
      final recH = viewportDependent ? dst.height : _scene.height;
      final recorder = ui.PictureRecorder();
      final recCanvas = ui.Canvas(recorder);
      final vecCanvas = FlutterVectorCanvas(
        recCanvas,
        imageCache: _imageCache,
        onImagePending: (_) {
          hadPendingImage = true;
          if (attached) markNeedsPaint();
        },
      );
      try {
        _scene.draw(
          vecCanvas,
          viewport: Rect2D.fromLTWH(0, 0, recW, recH),
          context: drawCtx,
        );
      } finally {
        hadPendingImage = hadPendingImage || vecCanvas.hadPendingImage;
        vecCanvas.dispose();
      }
      final picture = recorder.endRecording();
      if (!hadPendingImage) {
        final handle = dlCache.put(key, picture, recW, recH);
        _swapDisplayList(handle);
        _paintDisplayList(
          canvas,
          offset,
          dst,
          needsClip,
          handle,
          viewportDependent,
        );
        return;
      }
      // Incomplete frame waiting for async image upload: draw once without
      // polluting the shared cache and dispose post-frame.
      _drawPictureScaled(
        canvas,
        offset,
        dst,
        needsClip,
        picture,
        recW,
        recH,
        viewportDependent,
      );
      try {
        SchedulerBinding.instance.addPostFrameCallback(
          (_) => picture.dispose(),
        );
      } catch (_) {
        picture.dispose();
      }
      return;
    }

    final vecCanvas = FlutterVectorCanvas(
      canvas,
      imageCache: _imageCache,
      onImagePending: (_) {
        if (attached) markNeedsPaint();
      },
    );
    try {
      if (needsClip) {
        vecCanvas.save();
        vecCanvas.clipRect(
          Rect2D.fromLTWH(offset.dx, offset.dy, size.width, size.height),
        );
      }
      _scene.draw(
        vecCanvas,
        viewport: Rect2D.fromLTRB(dst.left, dst.top, dst.right, dst.bottom),
        context: drawCtx,
      );
      if (needsClip) vecCanvas.restore();
    } finally {
      vecCanvas.dispose();
    }
  }

  void _paintDisplayList(
    ui.Canvas canvas,
    Offset offset,
    Rect dst,
    bool needsClip,
    _VectorDisplayListHandle handle,
    bool nonScaling,
  ) {
    _drawPictureScaled(
      canvas,
      offset,
      dst,
      needsClip,
      handle.picture,
      handle.width,
      handle.height,
      nonScaling,
    );
  }

  void _drawPictureScaled(
    ui.Canvas canvas,
    Offset offset,
    Rect dst,
    bool needsClip,
    ui.Picture picture,
    double recW,
    double recH,
    bool nonScaling,
  ) {
    final sx = nonScaling || recW <= 0 ? 1.0 : dst.width / recW;
    final sy = nonScaling || recH <= 0 ? 1.0 : dst.height / recH;
    final needTx = dst.left != 0.0 || dst.top != 0.0;
    final needScale = (sx - 1.0).abs() > 1e-6 || (sy - 1.0).abs() > 1e-6;
    final needSave = needsClip || needTx || needScale;
    if (needSave) canvas.save();
    if (needsClip) canvas.clipRect(offset & size);
    if (needTx) canvas.translate(dst.left, dst.top);
    if (needScale) canvas.scale(sx, sy);
    canvas.drawPicture(picture);
    if (needSave) canvas.restore();
  }
}

final class _VectorDisplayListKey {
  _VectorDisplayListKey({
    required this.scene,
    required this.currentColorArgb,
    required this.tintArgb,
    required this.tokens,
    required this.palette,
    required this.strokeWidthScale,
    required this.resolvedImagesHash,
    required this.controller,
    required this.controllerRevision,
    required this.nonScalingW,
    required this.nonScalingH,
  }) : _hash = _computeHash(
         scene,
         currentColorArgb,
         tintArgb,
         tokens,
         palette,
         strokeWidthScale,
         resolvedImagesHash,
         controller,
         controllerRevision,
         nonScalingW,
         nonScalingH,
       );

  final FastSvgScene scene;
  final int? currentColorArgb;
  final int? tintArgb;
  final Map<String, Color32>? tokens;
  final FastSvgPalette? palette;
  final double strokeWidthScale;
  final int resolvedImagesHash;
  final FastSvgController? controller;
  final int controllerRevision;
  final int nonScalingW;
  final int nonScalingH;
  final int _hash;

  static int _computeHash(
    FastSvgScene scene,
    int? currentColorArgb,
    int? tintArgb,
    Map<String, Color32>? tokens,
    FastSvgPalette? palette,
    double strokeWidthScale,
    int resolvedImagesHash,
    FastSvgController? controller,
    int controllerRevision,
    int nonScalingW,
    int nonScalingH,
  ) {
    var tokHash = 0;
    if (tokens != null && tokens.isNotEmpty) {
      tokHash = tokens.length;
      for (final e in tokens.entries) {
        tokHash ^= Object.hash(e.key, e.value.argb);
      }
    }
    return Object.hash(
      identityHashCode(scene),
      currentColorArgb,
      tintArgb,
      tokHash,
      palette,
      strokeWidthScale,
      resolvedImagesHash,
      identityHashCode(controller),
      controllerRevision,
      nonScalingW,
      nonScalingH,
    );
  }

  @override
  int get hashCode => _hash;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! _VectorDisplayListKey || other._hash != _hash) return false;
    if (!identical(scene, other.scene) ||
        currentColorArgb != other.currentColorArgb ||
        tintArgb != other.tintArgb ||
        palette != other.palette ||
        strokeWidthScale != other.strokeWidthScale ||
        resolvedImagesHash != other.resolvedImagesHash ||
        !identical(controller, other.controller) ||
        controllerRevision != other.controllerRevision ||
        nonScalingW != other.nonScalingW ||
        nonScalingH != other.nonScalingH) {
      return false;
    }
    final a = tokens;
    final b = other.tokens;
    if (identical(a, b)) return true;
    final aEmpty = a == null || a.isEmpty;
    final bEmpty = b == null || b.isEmpty;
    if (aEmpty && bEmpty) return true;
    if (aEmpty != bEmpty || a!.length != b!.length) return false;
    for (final e in a.entries) {
      if (b[e.key] != e.value) return false;
    }
    return true;
  }
}

final class _VectorDisplayListHandle {
  _VectorDisplayListHandle(this.picture, this.width, this.height);

  final ui.Picture picture;
  final double width;
  final double height;

  int _pinCount = 0;
  bool _evicted = false;
  bool _disposed = false;

  bool get isDisposed => _disposed;

  void pin() {
    if (!_disposed) _pinCount++;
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
    final pic = picture;
    try {
      SchedulerBinding.instance.addPostFrameCallback((_) => pic.dispose());
    } catch (_) {
      pic.dispose();
    }
  }
}

/// Shared bounded LRU cache of resolution-independent Impeller/Skia vector
/// DisplayLists (`ui.Picture`) used internally by [FastSvgRenderMode.vector].
final class _VectorDisplayListCache {
  _VectorDisplayListCache();

  static const int _maxEntries = 256;
  static final _VectorDisplayListCache instance = _VectorDisplayListCache();

  final _entries = <_VectorDisplayListKey, _VectorDisplayListHandle>{};

  _VectorDisplayListHandle? lookup(_VectorDisplayListKey key) {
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

  _VectorDisplayListHandle put(
    _VectorDisplayListKey key,
    ui.Picture picture,
    double width,
    double height,
  ) {
    final old = _entries.remove(key);
    old?._markEvicted();
    final handle = _VectorDisplayListHandle(picture, width, height);
    _entries[key] = handle;
    while (_entries.length > _maxEntries) {
      final oldestKey = _entries.keys.first;
      final oldest = _entries.remove(oldestKey);
      oldest?._markEvicted();
    }
    return handle;
  }
}
