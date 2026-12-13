import 'dart:typed_data';

import 'src/dotlottie/decoder.dart';
import 'src/platform/gzip_stub.dart'
    if (dart.library.io) 'src/platform/gzip_io.dart';

export 'src/dotlottie/decoder.dart' show DotLottieManifest;

/// Returns the UTF-8 JSON bytes of a JSON, gzip/TGS or dotLottie source.
///
/// [animationId] selects a dotLottie animation and is ignored for JSON/TGS.
/// [themeId] overrides the selected animation’s initial v2 color theme.
/// An unknown ID throws [ArgumentError]. [maximumBytes] limits the decoded
/// JSON, independent of the compressed source size.
Uint8List decodeLottieBytes(
  List<int> bytes, {
  String? animationId,
  String? themeId,
  int maximumBytes = 16 * 1024 * 1024,
}) {
  if (maximumBytes <= 0) {
    throw ArgumentError.value(maximumBytes, 'maximumBytes');
  }
  if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
    return gunzipBytes(bytes, maximumBytes);
  }
  if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4b) {
    return decodeDotLottie(bytes, animationId, themeId, maximumBytes);
  }
  if (bytes.length > maximumBytes) {
    throw const FormatException('Lottie JSON exceeds decode budget');
  }
  return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
}
