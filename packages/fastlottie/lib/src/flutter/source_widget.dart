part of 'widget.dart';

/// Builds an error state and receives a callback that reloads the source.
typedef FastLottieErrorBuilder = Widget Function(
  BuildContext context,
  Object error,
  VoidCallback retry,
);

abstract class _FastLottieSource extends _FastLottieWidget {
  const _FastLottieSource({
    super.key,
    super.controller,
    super.width,
    super.height,
    super.fit,
    super.alignment,
    super.repeat,
    super.animate,
    super.mode,
    super.repaintBoundary,
    super.semanticLabel,
    super.excludeFromSemantics,
    this.options = const FastLottieOptions(),
    this.style = FastLottieStyle.empty,
    this.placeholderBuilder,
    this.errorBuilder,
  });

  /// Animation selection, compiler settings and style. Changing only
  /// the theme or indexed values reuses the loaded animation.
  final FastLottieOptions options;

  /// Rules applied after the style from [options].
  final FastLottieStyle style;

  FastLottieOptions get _effectiveOptions =>
      identical(style, FastLottieStyle.empty)
      ? options
      : options.withStyle(options.style.merge(style));

  /// Builds the content displayed while the source loads.
  final WidgetBuilder? placeholderBuilder;

  /// Builds the error state with a callback to retry loading.
  final FastLottieErrorBuilder? errorBuilder;

  Future<FastLottieComposition> _load(
    AssetBundle bundle,
    FastLottieCancelToken token,
    FastLottieOptions options,
  );
  bool _hasSameSource(_FastLottieSource other);
  bool get _usesDefaultBundle => false;

  @override
  State<_FastLottieSource> createState() => _FastLottieSourceState();
}

/// Loads and plays a declared Flutter asset containing JSON, gzip/TGS or dotLottie.
///
/// {@category User Guide}
class FastLottieAsset extends _FastLottieSource {
  /// Loads [name] from [bundle] or the nearest [DefaultAssetBundle].
  const FastLottieAsset(
    this.name, {
    super.key,
    super.controller,
    super.width,
    super.height,
    super.fit,
    super.alignment,
    super.repeat,
    super.animate,
    super.mode,
    super.repaintBoundary,
    super.semanticLabel,
    super.excludeFromSemantics,
    this.bundle,
    super.options,
    super.style,
    super.placeholderBuilder,
    super.errorBuilder,
  });

  /// Asset key declared in the application's pubspec.
  final String name;

  /// Optional bundle override; null uses the ambient bundle.
  final AssetBundle? bundle;

  @override
  bool get _usesDefaultBundle => bundle == null;

  @override
  Future<FastLottieComposition> _load(
    AssetBundle ambientBundle,
    FastLottieCancelToken token,
    FastLottieOptions options,
  ) async {
    final bytes = await loadAssetBytes(bundle ?? ambientBundle, name);
    if (token.isCancelled) throw const _SourceLoadCancelled();
    return FastLottieComposition.fromBytesAsync(bytes, options: options);
  }

  @override
  bool _hasSameSource(_FastLottieSource other) =>
      other is FastLottieAsset && other.name == name && other.bundle == bundle;
}

bool _bytesEqual(List<int> a, List<int> b) {
  if (identical(a, b)) return true;
  final len = a.length;
  if (len != b.length) return false;
  if (len == 0) return true;
  if (a is Uint8List && b is Uint8List) {
    return bytesEqualU8(a, b, len);
  }
  if (a[0] != b[0] || a[len - 1] != b[len - 1]) return false;
  for (var i = 1; i < len - 1; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Decodes and plays caller-supplied JSON, gzip/TGS or dotLottie bytes.
///
/// {@category User Guide}
class FastLottieBytes extends _FastLottieSource {
  /// Compiles [bytes] asynchronously on native platforms.
  /// Rebuilds with equal bytes and options reuse the decoded composition.
  const FastLottieBytes(
    this.bytes, {
    super.key,
    super.controller,
    super.width,
    super.height,
    super.fit,
    super.alignment,
    super.repeat,
    super.animate,
    super.mode,
    super.repaintBoundary,
    super.semanticLabel,
    super.excludeFromSemantics,
    super.options,
    super.style,
    super.placeholderBuilder,
    super.errorBuilder,
  });

  /// Encoded JSON, gzip/TGS or dotLottie source.
  final List<int> bytes;

  @override
  Future<FastLottieComposition> _load(
    AssetBundle bundle,
    FastLottieCancelToken token,
    FastLottieOptions options,
  ) => FastLottieComposition.fromBytesAsync(
    bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    options: options,
  );

  @override
  bool _hasSameSource(_FastLottieSource other) =>
      other is FastLottieBytes && _bytesEqual(other.bytes, bytes);
}

/// Fetches and plays a remote JSON, gzip/TGS or dotLottie composition.
/// Cancels an active request when removed or when its source changes.
///
/// {@category User Guide}
class FastLottieNetwork extends _FastLottieSource {
  /// Creates a player that loads its composition from an HTTP(S) source.
  const FastLottieNetwork({
    required this.uri,
    this.headers,
    this.sourceCacheDirectory,
    this.maximumNetworkBytes = 16 * 1024 * 1024,
    this.maximumSourceCacheBytes,
    this.loader,
    super.key,
    super.controller,
    super.width,
    super.height,
    super.fit,
    super.alignment,
    super.repeat,
    super.animate,
    super.mode,
    super.repaintBoundary,
    super.semanticLabel,
    super.excludeFromSemantics,
    super.options,
    super.style,
    super.placeholderBuilder,
    super.errorBuilder,
  });

  /// Location of the remote animation.
  final Uri uri;

  /// Optional headers sent with the request.
  final Map<String, String>? headers;

  /// Optional native directory for caching raw response bytes.
  final String? sourceCacheDirectory;

  /// Maximum response size for the default network loader.
  final int maximumNetworkBytes;

  /// Optional disk byte cap for [sourceCacheDirectory] on native platforms;
  /// null uses [FastLottieComposition.defaultMaximumNetworkDiskBytes].
  final int? maximumSourceCacheBytes;

  /// Optional alternate loader for raw animation bytes.
  final FastLottieNetworkByteLoader? loader;

  @override
  Future<FastLottieComposition> _load(
    AssetBundle bundle,
    FastLottieCancelToken token,
    FastLottieOptions options,
  ) => FastLottieComposition.loadNetwork(
    uri,
    headers: headers,
    options: options,
    cancelToken: token,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumBytes: maximumNetworkBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
    loader: loader,
  );

  @override
  bool _hasSameSource(_FastLottieSource other) =>
      other is FastLottieNetwork &&
      other.uri == uri &&
      mapEquals(other.headers, headers) &&
      other.sourceCacheDirectory == sourceCacheDirectory &&
      other.maximumNetworkBytes == maximumNetworkBytes &&
      other.maximumSourceCacheBytes == maximumSourceCacheBytes &&
      other.loader == loader;
}

class _SourceLoadCancelled implements Exception {
  const _SourceLoadCancelled();
}

class _FastLottieSourceState extends State<_FastLottieSource> {
  FastLottieCancelToken? _cancelToken;
  FastLottieComposition? _composition;
  Object? _error;
  AssetBundle? _bundle;
  FastLottieOptions? _loadedOptions;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextBundle = widget._usesDefaultBundle
        ? DefaultAssetBundle.of(context)
        : rootBundle;
    if (_bundle == null || nextBundle != _bundle) {
      _bundle = nextBundle;
      _startLoad();
    }
  }

  @override
  void didUpdateWidget(_FastLottieSource oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = _loadedOptions;
    final options = widget._effectiveOptions;
    if (previous == null ||
        previous.animationId != options.animationId ||
        previous.compliance != options.compliance ||
        previous.useSimd != options.useSimd ||
        !widget._hasSameSource(oldWidget)) {
      _bundle = widget._usesDefaultBundle
          ? DefaultAssetBundle.of(context)
          : rootBundle;
      _startLoad();
      return;
    }
    if (!previous.needsIndex && options.needsIndex) {
      _startLoad(keepVisible: true);
      return;
    }
    // A visible fallback cannot accept indexed edits. The new load reads
    // the latest style on completion, including changes during a drag.
    if (previous.needsIndex && _composition?.options.needsIndex == false) {
      return;
    }
    if (_composition != null) {
      _applyStyle(options);
    } else if (_error != null && previous != options) {
      _startLoad();
    }
  }

  void _applyStyle(FastLottieOptions next) {
    try {
      _composition = _composition!.restyled(next);
      _error = null;
    } catch (error) {
      // Retain the last valid composition for recovery without another fetch.
      _error = error;
    }
  }

  void _startLoad({bool keepVisible = false}) {
    _cancelToken?.cancel();
    final token = _cancelToken = FastLottieCancelToken();
    _loadedOptions = null;
    if (!keepVisible || _error != null) _composition = null;
    _error = null;
    unawaited(
      Future<FastLottieComposition>.sync(() {
        final options = widget._effectiveOptions;
        _loadedOptions = options;
        return widget._load(_bundle!, token, options);
      }).then<void>(
        (composition) async {
          if (!mounted || token.isCancelled) return;
          if (composition.hasImages && widget.mode.isVector) {
            await composition.prepareImages();
            if (!mounted || token.isCancelled) return;
          }
          setState(() {
            _composition = composition;
            _applyStyle(widget._effectiveOptions);
          });
        },
        onError: (Object error, StackTrace stack) {
          if (!mounted || token.isCancelled) return;
          if (_loadedOptions != null &&
              _loadedOptions != widget._effectiveOptions) {
            _startLoad(keepVisible: true);
            return;
          }
          setState(() {
            _composition = null;
            _error = error;
          });
        },
      ),
    );
  }

  void _retry() {
    if (mounted) setState(_startLoad);
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final composition = _composition;
    if (composition != null && _error == null) {
      return FastLottie(
        composition: composition,
        controller: widget.controller,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        alignment: widget.alignment,
        repeat: widget.repeat,
        animate: widget.animate,
        mode: widget.mode,
        repaintBoundary: widget.repaintBoundary,
        semanticLabel: widget.semanticLabel,
        excludeFromSemantics: widget.excludeFromSemantics,
      );
    }
    final error = _error;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: error == null
          ? widget.placeholderBuilder?.call(context)
          : widget.errorBuilder?.call(context, error, _retry),
    );
  }
}
