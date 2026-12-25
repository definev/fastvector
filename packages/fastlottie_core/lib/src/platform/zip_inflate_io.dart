import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Inflate a DEFLATE entry whose declared size passed the bundle budget.
Uint8List? tryInflateZipEntry(ZipFile file) {
  final data = file.getRawContent();
  if (data.length != file.compressedSize || file.crc32 != file.header!.crc32) {
    throw FormatException('Invalid dotLottie entry: ${file.filename}');
  }
  final declared = file.uncompressedSize;
  // Avoid trusting an inflated header size for tiny hostile payloads.
  final direct = declared <= 256 * 1024 || declared <= data.length * 32;
  final Uint8List? directBuf = direct ? Uint8List(declared) : null;
  final BytesBuilder? builder = direct ? null : BytesBuilder(copy: false);
  final filter = RawZLibFilter.inflateFilter(raw: true);
  var written = 0;

  void drain({required bool end}) {
    while (true) {
      final chunk = filter.processed(flush: end, end: end);
      if (chunk == null) return;
      final next = written + chunk.length;
      if (next > declared) {
        throw FormatException('Oversized dotLottie entry: ${file.filename}');
      }
      if (directBuf != null) {
        directBuf.setRange(written, next, chunk);
      } else {
        builder!.add(chunk);
      }
      written = next;
    }
  }

  // Bound the native input copy independently of the declared output size.
  const chunkSize = 64 * 1024;
  for (var start = 0; start < data.length; start += chunkSize) {
    final end = start + chunkSize;
    filter.process(data, start, end < data.length ? end : data.length);
    drain(end: false);
  }
  drain(end: true);
  final out = directBuf ?? builder!.takeBytes();
  if (written != declared ||
      out.length != declared ||
      getCrc32(out) != file.crc32) {
    throw FormatException('Invalid dotLottie entry: ${file.filename}');
  }
  return out;
}
