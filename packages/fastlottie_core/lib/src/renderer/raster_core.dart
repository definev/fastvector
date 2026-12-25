// Scene compilation and rasterization shared by Flutter and the browser worker.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart'
    hide
        NativeCoverageWorkspace,
        NativePixelBuffer,
        NativeTileEngine,
        isSimdSupported;
import 'package:fastvector/kernels.dart';

import '../../decoding.dart';
import '../dotlottie/decoder.dart';
import '../network/network_loader.dart';
import '../platform/compile_pool_stub.dart'
    if (dart.library.io) '../platform/compile_pool_io.dart';
import '../scene/lottie_json_reader.dart';
import '../scene/options.dart';
import '../scene/track.dart';

export 'package:fastvector/fastvector.dart' show RasterProfiler;

part '../scene/color_slots.dart';
part '../scene/property_bindings.dart';
part '../scene/compiler.dart';
part '../scene/content_key.dart';
part '../scene/expressions.dart';
part '../scene/flat_scene.dart';
part '../scene/fork.dart';
part '../scene/frame_changes.dart';
part '../scene/gradient.dart';
part '../scene/offset_path.dart';
part '../scene/path_ops.dart';
part '../scene/round_corners.dart';
part '../scene/scene.dart';
part '../scene/scene_census.dart';
part '../scene/streaming_compiler.dart';
part 'path_flattening.dart';
part 'profile_scene.dart';
part 'raster_workspace.dart';
part 'software_scene.dart';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');
const _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');
const _isJs = _isWeb && !_isWasm;

// Browser workers ship as a separate precompiled asset. Keep its pixel
// algorithm aligned with the Flutter web host, including inline fallback.
const defaultFuseFillTransforms =
    _isWeb || bool.fromEnvironment('FASTLOTTIE_FUSED_FILL', defaultValue: true);
const _useNativeBezier =
    isGeometryKernelSupported &&
    bool.fromEnvironment('FASTLOTTIE_NATIVE_BEZIER', defaultValue: true);

/// Monotonic version of FastLottie's software rasterization and scene
/// evaluation pixel semantics, independent of the `.flcache` container format
/// version ([BitstreamStore.version]).
///
/// Bump this whenever a renderer or evaluator change can alter output pixels
/// for the same compiled scene (`contentKey`), so persisted `.flcache` files
/// written by older releases are invalidated on upgrade instead of serving
/// stale frames.
///
/// History:
/// - 1: Legacy FLC1 v2 software rasterizer (clamped cubic-bezier easing t).
/// - 2: Unbounded cubic-bezier anticipation/overshoot easing and isolated
///      precomp blend backdrops.
/// - 3: Native tiled morph stroke closure and visibility interval fixes.
/// - 4: Consistent gradient color quantization and single-point tiled strokes.
/// - 5: Preserve animated parent dependencies in cloned precompositions.
/// - 6: Preserve half-open layer lifetimes at adjacent frame boundaries.
const int rasterSemanticsVersion = 6;

final class LottieScene {
  LottieScene._(
    this._base, [
    this.warnings = const [],
    this._themes,
    this._theme,
    Object? identity,
    this.workerSource,
    this._colors,
    FastLottieOptions? styleOptions,
  ]) : _identity = identity ?? Object(),
       options = styleOptions ?? _base.options;

  final _ThemeCache? _themes;
  final _ColorTheme? _theme;
  final Object _identity;

  /// Selected, unmodified JSON retained only for Flutter browser workers.
  final Uint8List? workerSource;

  /// Theme properties sent separately from the reusable browser worker source.
  String? get workerTheme => _theme?.workerProperties;

  /// True for style variants and forks of this compiled animation.
  bool sharesAnimationWith(LottieScene other) =>
      identical(_identity, other._identity);

  /// Bindings are available only on scenes compiled with indexing enabled.
  Iterable<LottieBinding> get bindings => _identity is _PropertyIndex
      ? _identity._entries.map((e) => e.$2)
      : const [];

  /// Replaces the complete style. Omit it to restore the initial theme.
  LottieScene withStyle([FastLottieStyle style = FastLottieStyle.empty]) {
    final next = options.withStyle(style);
    if (next == options) return this;
    return _restyle(next, _themes?.select(next));
  }

  LottieScene _styledTemplate(FastLottieOptions next) {
    final theme = _themes?.select(next);
    if (next.style.needsIndex || options.style.needsIndex) {
      final index = _identity;
      if (index is _PropertyIndex && index.supportsLayerEdits(next.style)) {
        final colors = _colorOverrides(theme, next.style);
        if (_sameColorTiming(index.template.slotPaints, colors)) {
          final base = next.style.needsIndex
              ? index.layerVariant(next)
              : index.template;
          return LottieScene._(
            base,
            warnings,
            _themes,
            theme,
            index,
            workerSource,
            colors,
            next,
          );
        }
      }
      return _restyle(next, theme);
    }
    final colors = _colorOverrides(theme, next.style);
    if (_sameColorTiming(_base.slotPaints, colors)) {
      return LottieScene._(
        _base,
        warnings,
        _themes,
        theme,
        _identity,
        workerSource,
        colors,
        next,
      );
    }
    return _restyle(next, theme, colors);
  }

  LottieScene _restyle(
    FastLottieOptions next,
    _ColorTheme? theme, [
    Map<String, Track>? colors,
  ]) {
    if (next.style.needsIndex || options.style.needsIndex) {
      final index = _identity;
      if (index is! _PropertyIndex) {
        throw StateError(
          'Compile with FastLottieOptions(indexProperties: true) before binding properties',
        );
      }
      return LottieScene._(
        index.apply(next, theme),
        warnings,
        _themes,
        theme,
        index,
        workerSource,
      );
    }
    final fork = _Fork(
      options: next,
      overrides: colors ?? _colorOverrides(theme, next.style),
    );
    return LottieScene._(
      fork.scene(_base),
      warnings,
      _themes,
      theme,
      _identity,
      workerSource,
    );
  }

  /// Drops the theme library before transferring a resolved scene to a worker.
  LottieScene get workerScene =>
      _themes == null && _colors == null && _identity is! _PropertyIndex
      ? this
      : LottieScene._(_compiler, warnings);

  factory LottieScene.compile(
    Map<String, dynamic> document,
    FastLottieOptions options, {
    bool collectWarnings = true,
  }) => _compile(document, options, collectWarnings, null, null);

  static LottieScene _compile(
    Map<String, dynamic> document,
    FastLottieOptions options,
    bool collectWarnings,
    _ThemeCache? themes,
    _ColorTheme? theme, {
    Map<String, Uint8List> bundleImages = const <String, Uint8List>{},
  }) {
    final warnings =
        collectWarnings && options.compliance == FastLottieCompliance.lenient
        ? <String, String>{}
        : null;
    final index = options.needsIndex ? _PropertyIndex() : null;
    final compiler = _Compiler(options, _colorOverrides(theme, options.style))
      ..compile(
        document,
        bundleImages: bundleImages,
        warnings: warnings,
        index: index,
      );
    if (index != null) {
      index.template = compiler;
      index._ranges.clear();
    }
    return LottieScene._(
      options.style.needsIndex ? index!.apply(options, theme) : compiler,
      warnings == null || warnings.isEmpty
          ? const []
          : List.unmodifiable([
              for (final entry in warnings.entries)
                FastLottieWarning(entry.key, entry.value),
            ]),
      themes,
      theme,
      index,
    );
  }

  /// Parses UTF-8 Lottie JSON directly into a compiled [RasterScene] using
  /// packed Bezier point/number slabs to cut transient DOM allocations.
  factory LottieScene.compileBytes(
    Uint8List utf8Json,
    FastLottieOptions options, {
    bool collectWarnings = true,
  }) => _compileBytes(utf8Json, options, collectWarnings, null, null);

  static LottieScene _compileBytes(
    Uint8List utf8Json,
    FastLottieOptions options,
    bool collectWarnings,
    _ThemeCache? themes,
    _ColorTheme? theme, {
    Map<String, Uint8List> bundleImages = const <String, Uint8List>{},
  }) {
    // Share the expression scan across the streaming and DOM compilers.
    // Both need the same answer before discarding unused layer names.
    final mayExpr = scanBytesForStringExpression(utf8Json);
    final streamed = options.needsIndex || mayExpr
        ? null
        : _tryCompileLottieBytesStreaming(
            utf8Json,
            options,
            bundleImages: bundleImages,
          );
    if (streamed != null) {
      if (themes == null && theme == null) return streamed;
      return LottieScene._(streamed._compiler, const [], themes, theme);
    }
    return _compile(
      parseScannedLottieJsonBytes(
        utf8Json,
        skipUnusedNames: !options.needsIndex,
        mayExpr: mayExpr,
      ),
      options,
      collectWarnings,
      themes,
      theme,
      bundleImages: bundleImages,
    );
  }

  /// Resolves a browser registration against an already compiled worker template.
  static LottieScene forWorker(
    Uint8List bytes,
    FastLottieOptions options,
    String? properties,
    LottieScene? template,
  ) {
    final theme = properties == null
        ? null
        : _ColorTheme(jsonDecode(properties) as Map<String, dynamic>, options);
    return template?._restyle(options, theme) ??
        _compileBytes(bytes, options, false, null, theme);
  }

  /// Decodes JSON, gzip/TGS or dotLottie and compiles the scene for headless use.
  factory LottieScene.fromBytes(
    List<int> bytes, {
    FastLottieOptions options = const FastLottieOptions(),
    bool retainWorkerSource = false,
  }) {
    final Uint8List json;
    _ThemeCache? themes;
    Map<String, Uint8List> bundleImages = const <String, Uint8List>{};
    if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4b) {
      final (source, library, images) = readDotLottieAnimationWithImages(
        bytes,
        options.animationId,
        16 * 1024 * 1024,
        themeId: options.style.themeId,
      );
      json = source;
      themes = _ThemeCache(library);
      bundleImages = images;
    } else {
      json = decodeLottieBytes(bytes);
    }
    final theme = themes?.select(options);
    final result = _compileBytes(
      json,
      options,
      true,
      themes,
      theme,
      bundleImages: bundleImages,
    );
    if (!_isWeb || !retainWorkerSource) return result;
    return LottieScene._(
      result._compiler,
      result.warnings,
      themes,
      theme,
      result._identity,
      identical(json, bytes) ? Uint8List.fromList(json) : json,
    );
  }

  /// Compiles JSON, TGS or dotLottie bytes on the native compile pool when available.
  static Future<LottieScene> fromBytesAsync(
    List<int> bytes, {
    FastLottieOptions options = const FastLottieOptions(),
  }) => runInCompilePool(bytes, options, false, _compileHeadless);

  /// Creates a loader with its own request coalescing and cache budget.
  static LottieNetworkLoader<LottieScene> networkLoader() =>
      LottieNetworkLoader(
        (bytes, options) => fromBytesAsync(bytes, options: options),
      );

  static LottieScene _compileHeadless(
    List<int> bytes,
    FastLottieOptions options,
    bool prepareForVector,
  ) => LottieScene.fromBytes(bytes, options: options);

  // A variant retains one template, never a chain of earlier variants.
  // Software rendering, workers and content hashing need resolved paints.
  // Vector forks can apply the overrides while copying the template once.
  final _Compiler _base;
  final Map<String, Track>? _colors;
  _Compiler? _resolved;
  _Compiler get _compiler => _colors == null
      ? _base
      : _resolved ??= _Fork(options: options, overrides: _colors).scene(_base);

  final List<FastLottieWarning> warnings;
  double get width => _base.width;
  double get height => _base.height;
  double get start => _base.start;
  double get end => _base.end;
  double get fps => _base.fps;
  int get commands => _base.commands;
  final FastLottieOptions options;

  /// Whether a browser worker must understand slots or vector modifiers.
  bool get needsVectorWorker => _base.needsVectorWorker || options.needsIndex;
  bool get isStatic => _base.isStatic;

  /// Whether this composition contains any compiled image layers (`ty: 2`).
  bool get hasImages => _base.imageAssets.isNotEmpty;

  /// Compiled image assets referenced by `ty: 2` layers in this composition.
  List<LottieImageAsset> get imageAssets => _base.imageAssets;

  /// Named timeline markers defined in the document (`markers`).
  List<LottieMarker> get markers => _base.markers;

  /// Returns the first marker matching [name] (falling back to trimmed
  /// comparison to handle After Effects trailing `\r\n`), or `null`.
  LottieMarker? marker(String name) => _findMarker(_base.markers, name);

  /// Returns the clamped `[0.0, 1.0]` normalized progress range for marker
  /// [name], or `null` if no matching marker exists.
  ({double start, double end})? markerProgressRange(String name) {
    final m = marker(name);
    if (m == null) return null;
    final span = end - start;
    if (!(span > 0.0)) return (start: 0.0, end: 1.0);
    final s = ((m.startFrame - start) / span).clamp(0.0, 1.0);
    final e = ((m.endFrame - start) / span).clamp(s, 1.0);
    return (start: s, end: e);
  }

  bool get hasCanonicalSourceFrames => _base.hasCanonicalSourceFrames;
  int canonicalSourceFrame(int index, int sourceTotalFrames) =>
      _base.canonicalSourceFrame(index, sourceTotalFrames);
  String get contentKey {
    final key = _computeCompositionContentKey(_compiler);
    // Device-space flattening can alter edge pixels, so it uses a separate
    // cache namespace from the original rasterizer.
    return defaultFuseFillTransforms ? '${key}_fused1' : key;
  }

  LottieScene fork({bool warm = false}) => LottieScene._(
    // Cache admission may already have resolved the paints for contentKey.
    _Fork(
      warm: warm,
      options: options,
      overrides: _resolved == null ? _colors : null,
    ).scene(_resolved ?? _base),
    warnings,
    _themes,
    _theme,
    _identity,
    workerSource,
  ).._isPlaybackFork = true;

  bool _isPlaybackFork = false;
  VectorPathFactory? _primaryPathFactory;
  Map<VectorPathFactory, _Compiler>? _alternateVectorCompilers;

  /// Evaluates [frame] and emits 2D commands using the target's path backend.
  void draw(VectorCanvas canvas, double frame) {
    final factory = canvas.paths;
    if (identical(_primaryPathFactory ??= factory, factory)) {
      _compiler.draw(canvas, frame);
    } else {
      final compilers = _alternateVectorCompilers ??= Map.identity();
      compilers
          .putIfAbsent(factory, () => _Fork().scene(_compiler))
          .draw(canvas, frame);
    }
  }

  void dispose() {
    (_resolved ?? _base).dispose();
    final alternates = _alternateVectorCompilers;
    if (alternates != null) {
      for (final compiler in alternates.values) {
        compiler.dispose();
      }
      alternates.clear();
    }
    _primaryPathFactory = null;
  }
}

/// Integration for immutable Flutter templates and their exclusive vector forks.
/// Kept out of the headless scene API.
extension VectorPlayback on LottieScene {
  /// May reuse timing and geometry from an undrawn composition template.
  LottieScene styledTemplate([FastLottieStyle style = FastLottieStyle.empty]) =>
      _styledTemplate(options.withStyle(style));

  /// Transfers private paths and paints. Layer edits rebuild root transforms
  /// and flat draw commands. The caller relinquishes [previous]
  /// on success. Never pass a template or a software session here.
  LottieScene? reuseVectorFork(LottieScene previous) {
    if (!sharesAnimationWith(previous) ||
        !previous._isPlaybackFork ||
        previous._alternateVectorCompilers != null ||
        identical(previous._base, _base)) {
      return null;
    }
    var playback = previous._base;
    if (options.style.needsIndex || previous.options.style.needsIndex) {
      final index = _identity;
      if (index is! _PropertyIndex ||
          !index.supportsLayerEdits(previous.options.style) ||
          // _styledTemplate only sets _colors on validated layer variants.
          (_colors == null && !index.supportsLayerEdits(options.style))) {
        return null;
      }
      final fork = _Fork();
      playback = _copyLayers(playback, options, (layer) {
        final target = _base.layers[layer.index];
        return fork.transform(target.transform, target);
      });
    }
    final colors = _colors ?? _colorOverrides(_theme, options.style);
    final paints = previous._base.slotPaints;
    if (!_sameColorTiming(paints, colors)) return null;
    for (final paint in paints) {
      // Animated tracks already have the correct keys and a private cursor.
      if (paint.color.isStatic) {
        paint.color = paint.colorSlot!.resolve(colors, paint.color);
      }
    }
    previous._isPlaybackFork = false;
    return LottieScene._(
        playback,
        warnings,
        _themes,
        _theme,
        _identity,
        workerSource,
        null,
        options,
      )
      .._isPlaybackFork = true
      .._primaryPathFactory = previous._primaryPathFactory;
  }
}

/// The original name of the compiled Lottie scene.
typedef RasterScene = LottieScene;

/// Draw into caller-owned pixels. [rowStride] is in pixels (not bytes) and
/// defaults to [width]. The allocation must hold rowStride * height pixels.
void renderSceneSoftware(
  RasterScene scene,
  double frame,
  NativePixelBuffer pixels,
  int width,
  int height,
  RasterWorkspace workspace, {
  int? rowStride,
}) => _renderSceneSoftware(
  scene._compiler,
  frame,
  pixels,
  width,
  height,
  workspace,
  rowStride: rowStride,
);
