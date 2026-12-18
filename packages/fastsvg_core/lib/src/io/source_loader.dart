import 'dart:typed_data';

import '../compiler.dart';
import '../diagnostics.dart';
import '../scene.dart';
import 'file_stub.dart' if (dart.library.io) 'file_io.dart';
import 'network_stub.dart'
    if (dart.library.io) 'network_io.dart'
    if (dart.library.js_interop) 'network_web.dart';
import 'request_coalescer.dart';
import 'source_types.dart';

/// Coordinates coalesced network fetching, validation-before-disk-caching, and
/// bounded file reading for [FastSvgDocument].
final class FastSvgSourceLoader {
  FastSvgSourceLoader._();

  static final FastSvgSourceLoader instance = FastSvgSourceLoader._();

  final _networkCoalescer = SvgRequestCoalescer<FastSvgScene>();
  final _fileCoalescer = SvgRequestCoalescer<FastSvgScene>();

  int _defaultMaxNetworkDiskBytes = defaultMaximumSvgNetworkDiskBytes;

  /// Default byte ceiling for native disk caches when `maximumSourceCacheBytes`
  /// is omitted (defaults to 32 MiB).
  int get defaultMaximumNetworkDiskBytes => _defaultMaxNetworkDiskBytes;
  set defaultMaximumNetworkDiskBytes(int value) {
    RangeError.checkNotNegative(value, 'defaultMaximumNetworkDiskBytes');
    _defaultMaxNetworkDiskBytes = value;
  }

  /// Fetches raw SVG bytes from [uri] over HTTP(S) or from
  /// [sourceCacheDirectory].
  Future<FastSvgNetworkFetchResult> fetchNetworkBytes(
    Uri uri, {
    Map<String, String>? headers,
    FastSvgCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 2 * 1024 * 1024,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
  }) {
    final diskCap = maximumSourceCacheBytes ?? _defaultMaxNetworkDiskBytes;
    RangeError.checkNotNegative(diskCap, 'maximumSourceCacheBytes');
    return platformFetchSvgBytes(
      uri,
      headers: headers,
      cancelToken: cancelToken,
      sourceCacheDirectory: sourceCacheDirectory,
      maximumBytes: maximumBytes,
      maximumCacheBytes: diskCap,
      responseTimeout: responseTimeout,
    );
  }

  /// Removes all cached raw SVG network payloads from [directoryPath].
  Future<void> clearNetworkDiskCache(String directoryPath) =>
      platformClearSvgNetworkCacheDirectory(directoryPath);

  /// Fetches (or reads from [sourceCacheDirectory]) and compiles a remote SVG
  /// into an immutable [FastSvgScene], coalescing concurrent equivalent
  /// requests.
  ///
  /// Disk caching occurs only after [FastSvgDocument.parseBytes] succeeds so
  /// invalid or error payloads never poison [sourceCacheDirectory].
  Future<FastSvgScene> loadNetwork(
    Uri uri, {
    Map<String, String>? headers,
    SvgCompileOptions options = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int? maximumBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? loader,
  }) async {
    final effectiveMaxBytes = maximumBytes ?? options.limits.maxSourceBytes;
    if (effectiveMaxBytes <= 0) {
      throw ArgumentError.value(effectiveMaxBytes, 'maximumBytes');
    }
    final diskCap = maximumSourceCacheBytes ?? _defaultMaxNetworkDiskBytes;
    RangeError.checkNotNegative(diskCap, 'maximumSourceCacheBytes');

    void checkCancelled(FastSvgCancelToken? token) {
      if (token?.isCancelled ?? false) {
        throw const FastSvgNetworkCancelledException();
      }
    }

    FastSvgScene compile(Uint8List bytes, FastSvgCancelToken? token) {
      checkCancelled(token);
      if (bytes.length > effectiveMaxBytes) {
        throw FastSvgNetworkException(
          uri,
          'Downloaded payload (${bytes.length} bytes) exceeds $effectiveMaxBytes bytes',
        );
      }
      final scene = FastSvgDocument.parseBytes(bytes, options: options);
      checkCancelled(token);
      return scene;
    }

    if (loader != null) {
      checkCancelled(cancelToken);
      final bytes = await loader(
        uri,
        headers: headers,
        cancelToken: cancelToken,
      );
      return compile(bytes, cancelToken);
    }

    final normalizedDir = _normalizeDir(sourceCacheDirectory);
    final requestHeaders = headers == null ? null : Map.of(headers);
    final coalesceKey = (
      canonicalSvgNetworkKey(uri, requestHeaders),
      options,
      normalizedDir,
      effectiveMaxBytes,
      normalizedDir != null ? diskCap : 0,
      responseTimeout,
    );

    return _networkCoalescer.run(
      coalesceKey,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        Future<FastSvgNetworkFetchResult> fetch(String? directory) =>
            platformFetchSvgBytes(
              uri,
              headers: requestHeaders,
              cancelToken: sharedToken,
              sourceCacheDirectory: directory,
              maximumBytes: effectiveMaxBytes,
              maximumCacheBytes: diskCap,
              cacheDownloadedBytes: false,
              responseTimeout: responseTimeout,
            );

        var result = await fetch(normalizedDir);
        if (result.fromDiskCache) {
          try {
            return compile(result.bytes, sharedToken);
          } on SvgParseException {
            if (normalizedDir != null) {
              await platformEvictSvgNetworkCacheEntry(
                uri,
                directoryPath: normalizedDir,
                headers: requestHeaders,
              );
            }
            result = await fetch(null);
          } on SvgStrictException {
            // Strict rejection is an option mismatch, not disk corruption;
            // rethrow unless user relaxes options.
            rethrow;
          }
        }

        final scene = compile(result.bytes, sharedToken);
        if (normalizedDir != null) {
          await platformCacheSvgNetworkBytes(
            uri,
            result.bytes,
            directoryPath: normalizedDir,
            headers: requestHeaders,
            maximumCacheBytes: diskCap,
            cancelToken: sharedToken,
          );
          checkCancelled(sharedToken);
        }
        return scene;
      },
    );
  }

  /// Stats a local SVG file to obtain its resolved path, size, and last
  /// modified timestamp.
  Future<FastSvgFileStat> statFile(
    String path, {
    FastSvgCancelToken? cancelToken,
  }) => platformStatSvgFile(path, cancelToken: cancelToken);

  /// Reads raw bytes from a local SVG file with size-budget enforcement and
  /// cancellation support.
  Future<Uint8List> readFileBytes(
    String path, {
    int maximumBytes = 2 * 1024 * 1024,
    FastSvgCancelToken? cancelToken,
  }) => platformReadSvgFileBytes(
    path,
    maximumBytes: maximumBytes,
    cancelToken: cancelToken,
  );

  /// Reads and compiles a local SVG file at [path] into an immutable
  /// [FastSvgScene], coalescing concurrent reads of the same file revision.
  Future<FastSvgScene> loadFile(
    String path, {
    SvgCompileOptions options = const SvgCompileOptions(),
    int? maximumBytes,
    FastSvgCancelToken? cancelToken,
  }) async {
    final effectiveMaxBytes = maximumBytes ?? options.limits.maxSourceBytes;
    if (effectiveMaxBytes <= 0) {
      throw ArgumentError.value(effectiveMaxBytes, 'maximumBytes');
    }
    if (cancelToken?.isCancelled ?? false) {
      throw const FastSvgNetworkCancelledException();
    }
    final stat = await platformStatSvgFile(path, cancelToken: cancelToken);
    if (stat.size > effectiveMaxBytes) {
      throw FastSvgFileException(
        path,
        'File size (${stat.size} bytes) exceeds limit ($effectiveMaxBytes bytes)',
      );
    }
    final coalesceKey = (stat, options, effectiveMaxBytes);
    return _fileCoalescer.run(
      coalesceKey,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        final bytes = await platformReadSvgFileBytes(
          stat.resolvedPath,
          maximumBytes: effectiveMaxBytes,
          cancelToken: sharedToken,
        );
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        return FastSvgDocument.parseBytes(bytes, options: options);
      },
    );
  }
}

String? _normalizeDir(String? directoryPath) {
  if (directoryPath == null || directoryPath.isEmpty) return null;
  var end = directoryPath.length;
  while (end > 1 &&
      (directoryPath.codeUnitAt(end - 1) == 47 ||
          directoryPath.codeUnitAt(end - 1) == 92)) {
    end--;
  }
  return end == directoryPath.length
      ? directoryPath
      : directoryPath.substring(0, end);
}
