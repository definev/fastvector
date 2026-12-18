import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'source_types.dart';

bool get isSvgFileLoadSupported => true;

Future<FastSvgFileStat> platformStatSvgFile(
  String path, {
  FastSvgCancelToken? cancelToken,
}) async {
  if (cancelToken?.isCancelled ?? false) {
    throw const FastSvgNetworkCancelledException();
  }
  if (path.isEmpty) {
    throw const FastSvgFileException('', 'File path must not be empty');
  }
  final file = File(path);
  final FileStat stat;
  try {
    stat = await file.stat();
  } on FileSystemException catch (error) {
    throw FastSvgFileException(path, 'Failed to stat file', cause: error);
  }
  if (cancelToken?.isCancelled ?? false) {
    throw const FastSvgNetworkCancelledException();
  }
  if (stat.type == FileSystemEntityType.notFound) {
    throw FastSvgFileException(path, 'File not found');
  }
  if (stat.type == FileSystemEntityType.directory) {
    throw FastSvgFileException(path, 'Path points to a directory, not a file');
  }
  if (stat.type != FileSystemEntityType.file &&
      stat.type != FileSystemEntityType.pipe) {
    throw FastSvgFileException(
      path,
      'Unsupported file system entity type: ${stat.type}',
    );
  }
  return FastSvgFileStat(
    resolvedPath: file.absolute.path,
    size: stat.size,
    modifiedMillisecondsSinceEpoch: stat.modified.millisecondsSinceEpoch,
  );
}

Future<Uint8List> platformReadSvgFileBytes(
  String path, {
  required int maximumBytes,
  FastSvgCancelToken? cancelToken,
}) async {
  if (maximumBytes <= 0) {
    throw ArgumentError.value(maximumBytes, 'maximumBytes');
  }
  if (cancelToken?.isCancelled ?? false) {
    throw const FastSvgNetworkCancelledException();
  }
  final stat = await platformStatSvgFile(path, cancelToken: cancelToken);
  if (stat.size > maximumBytes) {
    throw FastSvgFileException(
      path,
      'File size (${stat.size} bytes) exceeds limit ($maximumBytes bytes)',
    );
  }

  final file = File(path);
  final builder = BytesBuilder(copy: false);
  final done = Completer<Uint8List>();
  StreamSubscription<List<int>>? subscription;
  var total = 0;
  var aborted = false;

  void onCancel() {
    aborted = true;
    if (!done.isCompleted) {
      done.completeError(const FastSvgNetworkCancelledException());
    }
    unawaited(subscription?.cancel());
  }

  if (cancelToken?.isCancelled ?? false) {
    throw const FastSvgNetworkCancelledException();
  }
  cancelToken?.addCancelListener(onCancel);
  try {
    if (aborted || (cancelToken?.isCancelled ?? false)) {
      return await done.future;
    }
    subscription = file.openRead().listen(
      (chunk) {
        if (done.isCompleted) return;
        if (aborted || (cancelToken?.isCancelled ?? false)) {
          done.completeError(const FastSvgNetworkCancelledException());
          unawaited(subscription?.cancel());
          return;
        }
        total += chunk.length;
        if (total > maximumBytes) {
          done.completeError(
            FastSvgFileException(
              path,
              'File bytes read ($total) exceed limit ($maximumBytes bytes)',
            ),
          );
          unawaited(subscription?.cancel());
          return;
        }
        builder.add(chunk);
      },
      onError: (Object error, StackTrace stack) {
        if (done.isCompleted) return;
        if (aborted || (cancelToken?.isCancelled ?? false)) {
          done.completeError(const FastSvgNetworkCancelledException());
        } else {
          done.completeError(
            FastSvgFileException(path, 'Failed to read file', cause: error),
            stack,
          );
        }
      },
      onDone: () {
        if (done.isCompleted) return;
        if (aborted || (cancelToken?.isCancelled ?? false)) {
          done.completeError(const FastSvgNetworkCancelledException());
        } else {
          done.complete(builder.takeBytes());
        }
      },
      cancelOnError: true,
    );
    return await done.future;
  } finally {
    cancelToken?.removeCancelListener(onCancel);
  }
}
