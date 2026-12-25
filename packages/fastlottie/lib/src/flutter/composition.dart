import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data' show Uint16List;

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/playback.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

Future<Uint8List> loadAssetBytes(AssetBundle bundle, String name) async {
  final data = await bundle.load(name);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

/// Flutter units for immutable, worker-safe property rules.
extension FlutterLottieTarget on LottieTarget {
  /// Override an opaque sRGB color. Use opacity for alpha.
  LottieValue color(Color value) {
    if (value.a != 1.0) {
      throw ArgumentError.value(value, 'value', 'Expected an opaque color');
    }
    return rgb(value.toARGB32() & 0xffffff);
  }

  LottieValue position(Offset value) => positionXY(value.dx, value.dy);
  LottieValue translate(Offset delta) => translateXY(delta.dx, delta.dy);
  LottieValue scale(Offset factors) => scaleXY(factors.dx, factors.dy);
}

final _jsonBytesCodec = json.fuse(utf8);

FastLottieComposition _compileLottie(
  List<int> bytes,
  FastLottieOptions options,
  bool prepareForVector,
) {
  final comp = FastLottieComposition.fromBytes(bytes, options: options);
  comp.contentKey;
  if (prepareForVector) {
    comp.prepareForPlayback();
  }
  return comp;
}

/// Compiled, reusable composition. Each player owns its mutable render state.
///
/// {@category User Guide}
class FastLottieComposition {
  FastLottieComposition._(
    this.width,
    this.height,
    this.startFrame,
    this.endFrame,
    this.frameRate,
    this._template,
    this.options,
    this.isStatic,
    this._workerSource,
  );

  /// Compiles an owned copy of a JSON document synchronously.
  /// On web, also retains encoded source bytes for browser worker compilation.
  factory FastLottieComposition.fromJson(
    Map<String, dynamic> json, {
    FastLottieOptions options = const FastLottieOptions(),
  }) {
    const maxDepth = 256;
    dynamic copy(dynamic value, int depth) {
      if (depth > maxDepth) {
        throw const FormatException('JSON nesting depth exceeds $maxDepth');
      }
      if (value is Map<String, dynamic>) {
        return value.map((k, v) => MapEntry(k, copy(v, depth + 1)));
      }
      if (value is List) {
        return value.map((v) => copy(v, depth + 1)).toList();
      }
      return value;
    }

    return FastLottieComposition._fromOwned(
      copy(json, 0) as Map<String, dynamic>,
      options,
      sourceBytes: kIsWeb
          ? Uint8List.fromList(_jsonBytesCodec.encode(json))
          : null,
    );
  }

  static FastLottieComposition _fromOwned(
    Map<String, dynamic> owned,
    FastLottieOptions options, {
    Uint8List? sourceBytes,
  }) {
    final compiler = RasterScene.compile(owned, options);
    return FastLottieComposition._fromScene(compiler, sourceBytes);
  }

  /// Decodes JSON, gzip/TGS or dotLottie bytes and compiles synchronously.
  /// Use [fromBytesAsync] to move native compilation off the UI isolate.
  factory FastLottieComposition.fromBytes(
    List<int> bytes, {
    FastLottieOptions options = const FastLottieOptions(),
  }) {
    final scene = RasterScene.fromBytes(
      bytes,
      options: options,
      retainWorkerSource: kIsWeb,
    );
    return FastLottieComposition._fromScene(scene, scene.workerSource);
  }

  factory FastLottieComposition._fromScene(
    RasterScene scene,
    Uint8List? source,
  ) => FastLottieComposition._(
    scene.width,
    scene.height,
    scene.start,
    scene.end,
    scene.fps,
    scene,
    scene.options,
    scene.isStatic,
    source,
  );

  /// Applies a complete style without reloading or recompiling the animation.
  ///
  /// Pass no argument to reset to the initial theme and authored values.
  FastLottieComposition withStyle([
    FastLottieStyle style = FastLottieStyle.empty,
  ]) => restyled(options.withStyle(style));

  /// Discover named targets when compiled with indexProperties.
  Iterable<LottieBinding> get bindings => _template.bindings;

  /// Whether both compositions use the same compiled animation.
  bool sharesAnimationWith(FastLottieComposition other) =>
      _template.sharesAnimationWith(other._template);

  /// Decodes the source and compiles JSON using a persistent pool on native.
  /// Web compilation runs inline.
  ///
  /// Set [prepareForVector] true to eagerly pre-fork the first Tier-C vector
  /// scene on the compile worker; default `false` avoids wasted forks when
  /// using the Tier-B raster pipeline.
  static Future<FastLottieComposition> fromBytesAsync(
    List<int> bytes, {
    FastLottieOptions options = const FastLottieOptions(),
    bool prepareForVector = false,
  }) async {
    final comp = await runInCompilePool(
      bytes,
      options,
      prepareForVector,
      _compileLottie,
    );
    if (comp.hasImages) {
      if (prepareForVector || kIsWeb) {
        await comp.prepareImages();
      } else if (comp._needsSoftwarePlatformDecode) {
        await comp.prepareImages(forSoftware: true);
      }
    }
    return comp;
  }

  /// Loads a declared Flutter asset and compiles it via [fromBytesAsync].
  static Future<FastLottieComposition> loadAsset(
    String name, {
    AssetBundle? bundle,
    FastLottieOptions options = const FastLottieOptions(),
    bool prepareForVector = false,
  }) async {
    final bytes = await loadAssetBytes(bundle ?? rootBundle, name);
    return FastLottieComposition.fromBytesAsync(
      bytes,
      options: options,
      prepareForVector: prepareForVector,
    );
  }

  static final _network = LottieNetworkLoader<FastLottieComposition>(
    (bytes, options) => fromBytesAsync(bytes, options: options),
  );

  /// Default byte cap for raw disk cache entries.
  static int get defaultMaximumNetworkDiskBytes =>
      _network.defaultMaximumNetworkDiskBytes;
  static set defaultMaximumNetworkDiskBytes(int value) {
    _network.defaultMaximumNetworkDiskBytes = value;
  }

  /// Fetches raw JSON, TGS or dotLottie bytes over HTTP(S) or from the disk cache.
  static Future<FastLottieNetworkFetchResult> fetchNetworkBytes(
    Uri uri, {
    Map<String, String>? headers,
    FastLottieCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 16 * 1024 * 1024,
    int? maximumSourceCacheBytes,
  }) => _network.fetchNetworkBytes(
    uri,
    headers: headers,
    cancelToken: cancelToken,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumBytes: maximumBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
  );

  /// Clears cached raw network payloads.
  static Future<void> clearNetworkDiskCache(String directoryPath) =>
      _network.clearNetworkDiskCache(directoryPath);

  /// Downloads and compiles a remote Lottie, TGS or dotLottie composition.
  static Future<FastLottieComposition> loadNetwork(
    Uri uri, {
    Map<String, String>? headers,
    FastLottieOptions options = const FastLottieOptions(),
    FastLottieCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 16 * 1024 * 1024,
    int? maximumSourceCacheBytes,
    FastLottieNetworkByteLoader? loader,
  }) => _network.loadNetwork(
    uri,
    headers: headers,
    options: options,
    cancelToken: cancelToken,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumBytes: maximumBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
    loader: loader,
  );

  /// Authored canvas width.
  final double width;

  /// Authored canvas height.
  final double height;

  /// Inclusive first frame of playback.
  final double startFrame;

  /// Exclusive end frame of playback.
  final double endFrame;

  /// Authored frames per second.
  final double frameRate;

  /// Animation, compiler settings and current style.
  final FastLottieOptions options;

  /// Read-only diagnostics for data omitted during lenient compilation.
  List<FastLottieWarning> get warnings => _template.warnings;

  /// Whether every visible value and layer visibility is constant over playback.
  final bool isStatic;

  /// Whether this composition contains any embedded image layers (`ty: 2`).
  bool get hasImages => _template.hasImages;

  /// Named timeline markers authored in the document (`markers`).
  List<LottieMarker> get markers => _template.markers;

  /// Finds the first marker matching [name] (trimming trailing `\r\n`), or `null`.
  LottieMarker? marker(String name) => _template.marker(name);

  /// Returns the normalized `[0.0, 1.0]` progress range for marker [name],
  /// suitable for passing to `AnimationController.repeat(min: ..., max: ...)`.
  ({double start, double end})? markerProgressRange(String name) =>
      _template.markerProgressRange(name);

  bool get _needsSoftwarePlatformDecode =>
      !kIsWeb &&
      _template.imageAssets.any((a) => a.needsSoftwarePlatformDecode);

  /// Whether any image asset still needs GPU decoding/upload before vector draw.
  bool get hasUnpreparedVectorImages {
    final assets = _template.imageAssets;
    for (var i = 0; i < assets.length; i++) {
      final v = assets[i].vectorImage;
      if (v == null || (v is FlutterVectorImage && v.isDisposed)) {
        return true;
      }
    }
    return false;
  }

  /// Concurrently decodes image assets via Flutter's platform codecs directly
  /// into GPU textures (or CPU pixels when [forSoftware] is true) so vector
  /// rendering draws complete frames immediately with zero CPU pixel copies.
  Future<void> prepareImages({
    FlutterVectorImageCache? imageCache,
    bool forSoftware = false,
  }) async {
    final assets = _template.imageAssets;
    if (assets.isEmpty) return;
    final cache = imageCache ?? FlutterVectorImageCache.instance;
    await Future.wait(<Future<void>>[
      for (final asset in assets)
        _prepareSingleImage(asset, cache, forSoftware: forSoftware),
    ]);
  }

  static Future<void> _prepareSingleImage(
    LottieImageAsset asset,
    FlutterVectorImageCache cache, {
    required bool forSoftware,
  }) async {
    const opts = ImageDecodeOptions(
      maxDimension: LottieImageAsset.maxDimension,
      maxPixels: LottieImageAsset.maxPixels,
    );
    if (forSoftware) {
      if (asset.decodedPixels != null) return;
      final encoded = asset.encodedBytes;
      if (encoded == null) return;
      final decoded = await cache.decodePixels(encoded, options: opts);
      if (decoded != null) asset.attachRuntimeImage(decoded);
      return;
    }

    final existing = asset.vectorImage;
    if (existing is FlutterVectorImage && !existing.isDisposed) return;

    // Prefer direct concurrent OS hardware codec decode from compressed bytes
    // (skips CPU stb_image decode + CPU RGBA memory + upload round-trip).
    final encoded = asset.encodedBytes;
    if (encoded != null) {
      final handle = await cache.decodeGpu(encoded, options: opts);
      if (handle != null) {
        asset.attachRuntimeImage(handle.vectorImage);
        return;
      }
    }

    final pixels = asset.decodedPixels;
    if (pixels != null) {
      await cache.prepareGpu(pixels);
    }
  }

  final RasterScene _template;
  RasterScene? _preparedScene;

  // Only explicit preparation and oversized picture loops need dense slots.
  // Ordinary vector draws can look up one source sample on the template.
  late final _FrameSlots _frameSlots = _FrameSlots(this);
  // The compiler can normalize the JSON it consumes. Keep the original input
  // for independent compilation in a Web Worker as decoded UTF-8 JSON.
  final Uint8List? _workerSource;

  String? _contentKey;

  /// Deterministic hash identifying identical compiled animation content
  /// across instances, Isolates, and disk `.cache` sessions.
  String get contentKey => _contentKey ??= _template.contentKey;

  /// Prepares the first player's pure Dart state. Call on the decoding worker;
  /// this allocates no Path/Paint/Shader. Later players initialize lazily.
  void prepareForPlayback() {
    contentKey;
    _preparedScene ??= _template.fork(warm: true);
  }

  /// Discards any pre-forked scene instance to free memory when using raster playback.
  /// Subsequent vector playback requests will fork lazily from the immutable template.
  void discardPreparedScene() {
    _preparedScene = null;
  }

  @visibleForTesting
  /// Whether first-player state has already been prepared.
  bool get debugHasPreparedScene => _preparedScene != null;

  /// Authored composition dimensions in logical units.
  Size get size => Size(width, height);

  /// Playback duration of the authored frame interval.
  Duration get duration => Duration(
    microseconds: ((endFrame - startFrame) / frameRate * 1000000).round(),
  );

  /// Number of source frame samples in the authored interval.
  int get frameCount => (endFrame - startFrame).ceil();

  RasterScene _takeScene() {
    final prepared = _preparedScene;
    _preparedScene = null;
    return prepared ?? _template.fork();
  }

  void _recycleScene(RasterScene scene) {
    _preparedScene ??= scene;
  }
}

// Slots are shared by players of this composition. Keep the identity mapping
// implicit for animations where every source sample changes.
final class _FrameSlots {
  _FrameSlots(FastLottieComposition composition) {
    final frames = composition.quantizedFrameCount;
    if (composition.isStatic) {
      count = 1;
      return;
    }
    var next = 1;
    for (var i = 1; i < frames; i++) {
      if (composition.canonicalFrame(i) == i) {
        next++;
      } else if (_slots == null) {
        final slots = _slots = Uint16List(frames);
        for (var j = 0; j < i; j++) {
          slots[j] = j;
        }
      }
      _slots?[i] = next - 1;
    }
    count = next;
  }

  late final int count;
  Uint16List? _slots;

  int slot(int index) => count == 1 ? 0 : _slots?[index] ?? index;
}

// The player and worker pool use distinct scene ownership paths.
extension CompositionPlayback on FastLottieComposition {
  FastLottieComposition restyled(FastLottieOptions next) {
    if (options.style == next.style) return this;
    final scene = _template.styledTemplate(next.style);
    return FastLottieComposition._fromScene(scene, _workerSource);
  }

  RasterScene get sceneTemplate => _template;
  // Playback clamps before quantizing. A 10.5-frame span ends at 9.5,
  // so only integer samples 0 through 9 can be displayed.
  double get lastRelativeFrame => math.max(0.0, endFrame - startFrame - 1);
  int quantizeFrame(double relative) => (relative + 1e-7).floor();
  int get quantizedFrameCount => quantizeFrame(lastRelativeFrame) + 1;
  int canonicalFrame(int index) =>
      _template.canonicalSourceFrame(index, frameCount);
  int get retainedFrameCount => _frameSlots.count;
  int frameSlot(int index) => _frameSlots.slot(index);
  Uint8List? get workerSource => _workerSource;

  RasterScene takeScene() => _takeScene();
  void recycleScene(RasterScene scene) => _recycleScene(scene);
}

/// A detached compiled scene for experimental raster benchmarks.
@visibleForTesting
RasterScene debugForkRasterScene(FastLottieComposition composition) =>
    composition._template.fork(warm: true);

/// Takes the prepared scene, if still available, for a single raster owner.
/// A later player can still fork its own state from the immutable template.
@visibleForTesting
RasterScene? debugTakePreparedRasterScene(FastLottieComposition composition) {
  final prepared = composition._preparedScene;
  composition._preparedScene = null;
  return prepared;
}
