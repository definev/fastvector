import 'dart:typed_data';

import 'source_types.dart';

bool get isSvgNetworkFetchSupported => false;

Future<FastSvgNetworkFetchResult> platformFetchSvgBytes(
  Uri uri, {
  Map<String, String>? headers,
  FastSvgCancelToken? cancelToken,
  String? sourceCacheDirectory,
  int maximumBytes = 2 * 1024 * 1024,
  int maximumCacheBytes = defaultMaximumSvgNetworkDiskBytes,
  bool cacheDownloadedBytes = true,
  Duration responseTimeout = const Duration(seconds: 30),
}) {
  if (cancelToken?.isCancelled ?? false) {
    return Future<FastSvgNetworkFetchResult>.error(
      const FastSvgNetworkCancelledException(),
    );
  }
  return Future<FastSvgNetworkFetchResult>.error(
    UnsupportedError(
      'Direct SVG network loading requires dart:io, Flutter Web, or a custom network loader.',
    ),
  );
}

Future<void> platformCacheSvgNetworkBytes(
  Uri uri,
  Uint8List bytes, {
  required String directoryPath,
  Map<String, String>? headers,
  int maximumCacheBytes = defaultMaximumSvgNetworkDiskBytes,
  FastSvgCancelToken? cancelToken,
}) async {}

Future<void> platformEvictSvgNetworkCacheEntry(
  Uri uri, {
  required String directoryPath,
  Map<String, String>? headers,
}) async {}

Future<void> platformClearSvgNetworkCacheDirectory(
  String directoryPath,
) async {}
