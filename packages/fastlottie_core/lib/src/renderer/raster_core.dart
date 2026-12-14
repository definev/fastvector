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
import '../network/network_loader.dart';
import '../platform/compile_pool_stub.dart'
    if (dart.library.io) '../platform/compile_pool_io.dart';
import '../scene/lottie_json_reader.dart';
import '../scene/options.dart';
import '../scene/track.dart';

export 'package:fastvector/fastvector.dart' show RasterProfiler;

part '../scene/compiler.dart';
part '../scene/content_key.dart';
part '../scene/expressions.dart';
part '../scene/flat_scene.dart';
part '../scene/fork.dart';
part '../scene/frame_changes.dart';
part '../scene/gradient.dart';
part '../scene/path_ops.dart';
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
const int rasterSemanticsVersion = 5;

final class LottieScene {
  LottieScene._(this._compiler, [this.warnings = const []]);

  factory LottieScene.compile(
    Map<String, dynamic> document,
    FastLottieOptions options, {
    bool collectWarnings = true,
  }) {
    final warnings =
        collectWarnings && options.compliance == FastLottieCompliance.lenient
        ? <String, String>{}
        : null;
    final compiler = _Compiler(options)..compile(document, warnings: warnings);
    return LottieScene._(
      compiler,
      warnings == null || warnings.isEmpty
          ? const []
          : List.unmodifiable([
              for (final entry in warnings.entries)
                FastLottieWarning(entry.key, entry.value),
            ]),
    );
  }

  /// Parses UTF-8 Lottie JSON directly into a compiled [RasterScene] using
  /// packed Bezier point/number slabs to cut transient DOM allocations.
  factory LottieScene.compileBytes(
    Uint8List utf8Json,
    FastLottieOptions options, {
    bool collectWarnings = true,
  }) {
    final streamed = _tryCompileLottieBytesStreaming(utf8Json, options);
    if (streamed != null) return streamed;
    return RasterScene.compile(
      parseLottieJsonBytes(utf8Json, skipUnusedNames: true),
      options,
      collectWarnings: collectWarnings,
    );
  }

  /// Decodes JSON, gzip/TGS or dotLottie and compiles the scene for headless use.
  factory LottieScene.fromBytes(
    List<int> bytes, {
    FastLottieOptions options = const FastLottieOptions(),
  }) => LottieScene.compileBytes(
    decodeLottieBytes(bytes, animationId: options.animationId),
    options,
  );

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

  final _Compiler _compiler;
  final List<FastLottieWarning> warnings;
  double get width => _compiler.width;
  double get height => _compiler.height;
  double get start => _compiler.start;
  double get end => _compiler.end;
  double get fps => _compiler.fps;
  int get commands => _compiler.commands;
  FastLottieOptions get options => _compiler.options;
  bool get isStatic => _compiler.isStatic;
  bool get hasCanonicalSourceFrames => _compiler.hasCanonicalSourceFrames;
  int canonicalSourceFrame(int index, int sourceTotalFrames) =>
      _compiler.canonicalSourceFrame(index, sourceTotalFrames);
  String get contentKey {
    final key = _computeCompositionContentKey(_compiler);
    // Device-space flattening can alter edge pixels, so it uses a separate
    // cache namespace from the original rasterizer.
    return defaultFuseFillTransforms ? '${key}_fused1' : key;
  }

  LottieScene fork({bool warm = false}) =>
      LottieScene._(_Fork(warm: warm).scene(_compiler), warnings);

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
    _compiler.dispose();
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
