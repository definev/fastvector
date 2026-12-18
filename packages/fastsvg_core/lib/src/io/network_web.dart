import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'request_coalescer.dart';
import 'source_types.dart';

bool get isSvgNetworkFetchSupported => true;

final _webFetchCoalescer = SvgRequestCoalescer<FastSvgNetworkFetchResult>();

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
  if (maximumBytes <= 0) {
    return Future<FastSvgNetworkFetchResult>.error(
      ArgumentError.value(maximumBytes, 'maximumBytes'),
    );
  }
  if (maximumCacheBytes < 0) {
    return Future<FastSvgNetworkFetchResult>.error(
      RangeError.value(maximumCacheBytes, 'maximumCacheBytes'),
    );
  }
  if (cancelToken?.isCancelled ?? false) {
    return Future<FastSvgNetworkFetchResult>.error(
      const FastSvgNetworkCancelledException(),
    );
  }

  final initialHeaders = headers == null ? null : Map.of(headers);
  final resolved = Uri.parse(web.document.baseURI).resolveUri(uri);
  if (!resolved.isScheme('http') && !resolved.isScheme('https')) {
    return Future<FastSvgNetworkFetchResult>.error(
      FastSvgNetworkException(uri, 'Only http and https URIs are supported'),
    );
  }
  final key = (
    canonicalSvgNetworkKey(resolved, initialHeaders),
    maximumBytes,
    responseTimeout,
  );
  return _webFetchCoalescer.run(
    key,
    cancelToken: cancelToken,
    start: (sharedToken) => _fetchOnce(
      uri,
      resolved,
      headers: initialHeaders,
      cancelToken: sharedToken,
      maximumBytes: maximumBytes,
      responseTimeout: responseTimeout,
    ),
  );
}

Future<FastSvgNetworkFetchResult> _fetchOnce(
  Uri originalUri,
  Uri resolvedUri, {
  required Map<String, String>? headers,
  required FastSvgCancelToken cancelToken,
  required int maximumBytes,
  required Duration responseTimeout,
}) async {
  final controller = web.AbortController();
  var aborted = false;
  var timedOut = false;
  var timeoutPhase = 'headers';
  Timer? timeoutTimer;

  void resetTimeout(String phase) {
    if (timedOut || aborted) return;
    timeoutPhase = phase;
    timeoutTimer?.cancel();
    timeoutTimer = Timer(responseTimeout, () {
      timedOut = true;
      controller.abort();
    });
  }

  void onCancel() {
    aborted = true;
    controller.abort();
  }

  cancelToken.addCancelListener(onCancel);
  web.ReadableStreamDefaultReader? reader;
  var streamDone = false;
  int? statusCode;
  try {
    if (aborted || cancelToken.isCancelled) {
      throw const FastSvgNetworkCancelledException();
    }
    final jsHeaders = web.Headers();
    jsHeaders.set(
      'Accept',
      'image/svg+xml, application/xml;q=0.9, text/xml;q=0.8, */*;q=0.5',
    );
    headers?.forEach((k, v) => jsHeaders.set(k, v));

    final init = web.RequestInit(
      method: 'GET',
      signal: controller.signal,
      headers: jsHeaders,
    );
    resetTimeout('headers');
    final response = await web.window
        .fetch(resolvedUri.toString().toJS, init)
        .toDart;
    if (aborted || cancelToken.isCancelled) {
      unawaited(_cancelBody(response.body));
      throw const FastSvgNetworkCancelledException();
    }
    final status = statusCode = response.status;
    if (timedOut) {
      unawaited(_cancelBody(response.body));
      throw FastSvgNetworkException(
        originalUri,
        'Timed out waiting for response $timeoutPhase',
        statusCode: status,
      );
    }
    if (status < 200 || status >= 300) {
      unawaited(_cancelBody(response.body));
      throw FastSvgNetworkException(
        originalUri,
        'Unexpected HTTP status $status',
        statusCode: status,
      );
    }
    final lengthHeader = response.headers.get('content-length');
    final declaredLength = lengthHeader == null
        ? null
        : int.tryParse(lengthHeader.trim());
    if (declaredLength != null && declaredLength > maximumBytes) {
      unawaited(_cancelBody(response.body));
      throw FastSvgNetworkException(
        originalUri,
        'Response Content-Length ($declaredLength) exceeds $maximumBytes bytes',
        statusCode: status,
      );
    }

    final body = response.body;
    final Uint8List bytes;
    if (body != null) {
      reader = body.getReader() as web.ReadableStreamDefaultReader;
      final builder = BytesBuilder(copy: false);
      var total = 0;
      while (true) {
        resetTimeout('data');
        final chunk = await reader.read().toDart;
        if (aborted || cancelToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        if (timedOut) {
          throw FastSvgNetworkException(
            originalUri,
            'Timed out waiting for response $timeoutPhase',
            statusCode: status,
          );
        }
        if (chunk.done) {
          streamDone = true;
          break;
        }
        final value = chunk.value;
        if (value == null) continue;
        final slice = (value as JSUint8Array).toDart;
        total += slice.length;
        if (total > maximumBytes) {
          controller.abort();
          throw FastSvgNetworkException(
            originalUri,
            'Downloaded payload exceeds $maximumBytes bytes',
            statusCode: status,
          );
        }
        builder.add(slice);
      }
      bytes = builder.takeBytes();
    } else {
      throw FastSvgNetworkException(
        originalUri,
        'Response body stream unavailable',
        statusCode: status,
      );
    }

    if (aborted || cancelToken.isCancelled) {
      throw const FastSvgNetworkCancelledException();
    }
    return FastSvgNetworkFetchResult(bytes, fromDiskCache: false);
  } on FastSvgNetworkCancelledException {
    rethrow;
  } on FastSvgNetworkException {
    rethrow;
  } catch (error) {
    if (aborted || cancelToken.isCancelled) {
      throw const FastSvgNetworkCancelledException();
    }
    if (timedOut) {
      throw FastSvgNetworkException(
        originalUri,
        'Timed out waiting for response $timeoutPhase',
        statusCode: statusCode,
      );
    }
    throw FastSvgNetworkException(
      originalUri,
      error.toString(),
      statusCode: statusCode,
    );
  } finally {
    timeoutTimer?.cancel();
    cancelToken.removeCancelListener(onCancel);
    if (reader != null && !streamDone) {
      try {
        unawaited(reader.cancel().toDart.catchError((Object _) => null));
      } catch (_) {}
    }
  }
}

Future<void> _cancelBody(web.ReadableStream? body) async {
  if (body == null) return;
  try {
    await body.cancel().toDart;
  } catch (_) {}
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
