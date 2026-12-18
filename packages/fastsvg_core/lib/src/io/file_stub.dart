import 'dart:typed_data';

import 'source_types.dart';

bool get isSvgFileLoadSupported => false;

Future<FastSvgFileStat> platformStatSvgFile(
  String path, {
  FastSvgCancelToken? cancelToken,
}) {
  if (cancelToken?.isCancelled ?? false) {
    return Future<FastSvgFileStat>.error(
      const FastSvgNetworkCancelledException(),
    );
  }
  return Future<FastSvgFileStat>.error(
    UnsupportedError(
      'Loading local SVG files is not supported on this platform. '
      'Use FastSvg.memory, FastSvg.asset, or FastSvg.network instead.',
    ),
  );
}

Future<Uint8List> platformReadSvgFileBytes(
  String path, {
  required int maximumBytes,
  FastSvgCancelToken? cancelToken,
}) {
  if (cancelToken?.isCancelled ?? false) {
    return Future<Uint8List>.error(const FastSvgNetworkCancelledException());
  }
  return Future<Uint8List>.error(
    UnsupportedError(
      'Loading local SVG files is not supported on this platform. '
      'Use FastSvg.memory, FastSvg.asset, or FastSvg.network instead.',
    ),
  );
}
