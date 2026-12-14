"""Build an isolated benchmark entry point without changing fastlottie_core."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = root / 'packages/fastlottie_core/lib/src/dotlottie/decoder.dart'
out = root / 'example/.dart_tool/decode_bench'
out.mkdir(parents=True, exist_ok=True)
code = source.read_text()


def replace_once(before, after):
    global code
    if code.count(before) != 1:
        raise RuntimeError(f'Update benchmark for decoder change: {before}')
    code = code.replace(before, after)


replace_once("""import '../platform/zip_inflate_stub.dart'
    if (dart.library.io) '../platform/zip_inflate_io.dart';
import '../scene/options.dart';""", """
import 'package:fastlottie_core/fastlottie_core.dart' show UnsupportedLottieException;
import 'package:fastlottie_core/src/dotlottie/decoder.dart' as production;
import '../../benchmark/decode.dart';
""")
# Keep the archive control independent of the production threshold.
start = code.index('    // Only animation JSON')
end = code.index('    // archive caps inflation', start)
code = code[:start] + code[end:]
replace_once('final bytes = file.getStream().toUint8List();', '''
    if (!stored && variant != Method.archive) {
      final bytes = inflate(file.getRawContent(), file.uncompressedSize);
      if (file.crc32 != file.header!.crc32 || getCrc32(bytes) != file.crc32) {
        throw FormatException('Invalid CRC: $name');
      }
      return bytes;
    }
    final bytes = file.getStream().toUint8List();''')
theme_decode = '''const ZLibDecoder().decodeBytes(
            raw,
            raw: true,
            throwOnError: true,
            maxOutputSize: entry.size,
          )'''
replace_once(theme_decode, 'variant == Method.archive ? ' + theme_decode + ' : inflate(raw, entry.size)')
code += """
Future<void> main() => runBenchmark((source, method) {
  const limit = 16 * 1024 * 1024;
  if (method == Method.hybrid) {
    final (json, themes) = production.readDotLottieAnimation(source, null, limit);
    return (json, themes.initial == null ? null : themes.properties(themes.initial!));
  }
  variant = method;
  final (json, themes) = readDotLottieAnimation(source, null, limit);
  return (json, themes.initial == null ? null : themes.properties(themes.initial!));
});

late Method variant;
Uint8List inflate(Uint8List raw, int size) =>
    variant == Method.codec ? codec(raw, size) : filter(raw, size);
"""
(out / 'main.dart').write_text(code)
