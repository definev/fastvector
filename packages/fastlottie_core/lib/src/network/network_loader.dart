import 'dart:typed_data';

import '../scene/options.dart';
import 'network_coalescer.dart';
import 'network_stub.dart'
    if (dart.library.io) 'network_io.dart'
    if (dart.library.js_interop) 'network_web.dart';
import 'network_types.dart' as types show defaultMaximumNetworkDiskBytes;
import 'network_types.dart' hide defaultMaximumNetworkDiskBytes;

/// Fetches and validates Lottie sources, sharing concurrent equivalent requests.
final class LottieNetworkLoader<T> {
  LottieNetworkLoader(this._compile);

  final Future<T> Function(Uint8List bytes, FastLottieOptions options) _compile;
  final _coalescer = NetworkRequestCoalescer<T>();

  int _maximum = types.defaultMaximumNetworkDiskBytes;
  int get defaultMaximumNetworkDiskBytes => _maximum;
  set defaultMaximumNetworkDiskBytes(int value) {
    RangeError.checkNotNegative(value, 'defaultMaximumNetworkDiskBytes');
    _maximum = value;
  }

  /// Fetches raw animation bytes over HTTP/HTTPS or from [sourceCacheDirectory],
  /// supporting immediate abort via [cancelToken] and bounded LRU disk caching.
  Future<FastLottieNetworkFetchResult> fetchNetworkBytes(
    Uri uri, {
    Map<String, String>? headers,
    FastLottieCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 16 * 1024 * 1024,
    int? maximumSourceCacheBytes,
  }) async {
    final diskCap = maximumSourceCacheBytes ?? defaultMaximumNetworkDiskBytes;
    RangeError.checkNotNegative(diskCap, 'maximumSourceCacheBytes');
    return platformFetchLottieBytes(
      uri,
      headers: headers,
      cancelToken: cancelToken,
      sourceCacheDirectory: sourceCacheDirectory,
      maximumBytes: maximumBytes,
      maximumCacheBytes: diskCap,
    );
  }

  /// Clears cached raw network payloads from [directoryPath].
  Future<void> clearNetworkDiskCache(String directoryPath) =>
      platformClearNetworkCacheDirectory(directoryPath);

  /// Downloads (or reads from [sourceCacheDirectory]) and compiles a remote
  /// JSON, TGS or dotLottie composition, coalescing
  /// concurrent requests for the same resource.
  Future<T> loadNetwork(
    Uri uri, {
    Map<String, String>? headers,
    FastLottieOptions options = const FastLottieOptions(),
    FastLottieCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 16 * 1024 * 1024,
    int? maximumSourceCacheBytes,
    FastLottieNetworkByteLoader? loader,
  }) async {
    final diskCap = maximumSourceCacheBytes ?? defaultMaximumNetworkDiskBytes;
    RangeError.checkNotNegative(diskCap, 'maximumSourceCacheBytes');

    void checkCancelled(FastLottieCancelToken? token) {
      if (token?.isCancelled ?? false) {
        throw const FastLottieNetworkCancelledException();
      }
    }

    Future<T> compile(Uint8List bytes, FastLottieCancelToken? token) async {
      checkCancelled(token);
      final composition = await _compile(bytes, options);
      checkCancelled(token);
      return composition;
    }

    if (loader != null) {
      checkCancelled(cancelToken);
      return compile(
        await loader(uri, headers: headers, cancelToken: cancelToken),
        cancelToken,
      );
    }

    String? normalizedCacheDir;
    if (sourceCacheDirectory != null && sourceCacheDirectory.isNotEmpty) {
      var end = sourceCacheDirectory.length;
      while (end > 1 &&
          (sourceCacheDirectory.codeUnitAt(end - 1) == 47 ||
              sourceCacheDirectory.codeUnitAt(end - 1) == 92)) {
        end--;
      }
      normalizedCacheDir = end == sourceCacheDirectory.length
          ? sourceCacheDirectory
          : sourceCacheDirectory.substring(0, end);
    }
    final requestHeaders = headers == null ? null : Map.of(headers);
    final coalesceKey = (
      canonicalNetworkRequestKey(uri, requestHeaders),
      options,
      normalizedCacheDir,
      maximumBytes,
      normalizedCacheDir != null ? diskCap : 0,
    );
    return _coalescer.run(
      coalesceKey,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        Future<FastLottieNetworkFetchResult> fetch(String? directory) =>
            platformFetchLottieBytes(
              uri,
              headers: requestHeaders,
              cancelToken: sharedToken,
              sourceCacheDirectory: directory,
              maximumBytes: maximumBytes,
              maximumCacheBytes: diskCap,
              cacheDownloadedBytes: false,
            );
        var result = await fetch(sourceCacheDirectory);
        if (result.fromDiskCache) {
          try {
            return await compile(result.bytes, sharedToken);
          } on FormatException {
            // A raw cache entry may predate validation or come from a raw fetch.
            result = await fetch(null);
          }
        }
        final composition = await compile(result.bytes, sharedToken);
        if (sourceCacheDirectory != null) {
          await platformCacheNetworkBytes(
            uri,
            result.bytes,
            directoryPath: sourceCacheDirectory,
            headers: requestHeaders,
            maximumCacheBytes: diskCap,
            cancelToken: sharedToken,
          );
          checkCancelled(sharedToken);
        }
        return composition;
      },
    );
  }
}
