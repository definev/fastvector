import 'dart:typed_data';

/// Callback invoked when an in-flight SVG load is cancelled.
typedef FastSvgCancelCallback = void Function();

/// Default byte ceiling for the native raw SVG network disk cache (32 MiB).
const int defaultMaximumSvgNetworkDiskBytes = 32 * 1024 * 1024;

/// Thrown when an in-flight SVG network or file load is aborted via
/// [FastSvgCancelToken].
final class FastSvgNetworkCancelledException implements Exception {
  const FastSvgNetworkCancelledException();

  @override
  String toString() => 'FastSvg load cancelled';
}

/// Thrown when fetching a remote SVG resource fails.
final class FastSvgNetworkException implements Exception {
  const FastSvgNetworkException(this.uri, this.message, {this.statusCode});

  final Uri uri;
  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode == null
      ? 'FastSvgNetworkException($uri): $message'
      : 'FastSvgNetworkException($uri, HTTP $statusCode): $message';
}

/// Thrown when reading a local SVG file fails (missing file, directory, size
/// budget exceeded, or I/O error).
final class FastSvgFileException implements Exception {
  const FastSvgFileException(this.path, this.message, {this.cause});

  final String path;
  final String message;
  final Object? cause;

  @override
  String toString() => cause == null
      ? 'FastSvgFileException($path): $message'
      : 'FastSvgFileException($path): $message ($cause)';
}

/// Coordinates aborting in-flight network or file loads when widgets unmount
/// or their source changes.
final class FastSvgCancelToken {
  bool _cancelled = false;
  final List<FastSvgCancelCallback> _listeners = <FastSvgCancelCallback>[];

  bool get isCancelled => _cancelled;

  void addCancelListener(FastSvgCancelCallback listener) {
    if (_cancelled) {
      listener();
      return;
    }
    _listeners.add(listener);
  }

  void removeCancelListener(FastSvgCancelCallback listener) {
    _listeners.remove(listener);
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final snapshot = List<FastSvgCancelCallback>.of(
      _listeners,
      growable: false,
    );
    _listeners.clear();
    for (final listener in snapshot) {
      try {
        listener();
      } catch (_) {}
    }
  }
}

/// Result of a platform SVG byte fetch, indicating whether bytes came from the
/// local disk cache instead of an HTTP round-trip.
final class FastSvgNetworkFetchResult {
  const FastSvgNetworkFetchResult(this.bytes, {required this.fromDiskCache});

  final Uint8List bytes;
  final bool fromDiskCache;
}

/// Lightweight metadata snapshot for a local SVG file used to validate
/// in-memory caches against on-disk edits.
final class FastSvgFileStat {
  const FastSvgFileStat({
    required this.resolvedPath,
    required this.size,
    required this.modifiedMillisecondsSinceEpoch,
  });

  final String resolvedPath;
  final int size;
  final int modifiedMillisecondsSinceEpoch;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgFileStat &&
          other.resolvedPath == resolvedPath &&
          other.size == size &&
          other.modifiedMillisecondsSinceEpoch ==
              modifiedMillisecondsSinceEpoch;

  @override
  int get hashCode =>
      Object.hash(resolvedPath, size, modifiedMillisecondsSinceEpoch);
}

/// Custom byte loader hook for [FastSvgDocument.loadNetwork] and
/// `FastSvg.network` (e.g., to inject `package:http`, `dio`, or auth clients).
typedef FastSvgNetworkByteLoader =
    Future<Uint8List> Function(
      Uri uri, {
      Map<String, String>? headers,
      FastSvgCancelToken? cancelToken,
    });
