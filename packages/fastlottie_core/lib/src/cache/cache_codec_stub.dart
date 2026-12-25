import 'dart:typed_data';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

bool? decodeCacheFrameNative(
  Uint8List src,
  int offset,
  int length,
  Uint8List dst,
  int outputLength,
  bool raw,
  int? crc,
  Uint32List table,
) => null;

({int length, int crc, int fpHi, int fpLo})? encodeCacheFrameNative(
  Uint8List src,
  int length,
  Uint8List dst,
  Int32List hash,
  Uint32List table,
) => null;

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _rowNonZeroU32Unchecked(Uint32List pixels, int start, int end) {
  var i = start;
  var acc = 0;
  final end8 = end - 7;
  while (i < end8) {
    acc |= (pixels[i] | pixels[i + 1]) | (pixels[i + 2] | pixels[i + 3]);
    acc |= (pixels[i + 4] | pixels[i + 5]) | (pixels[i + 6] | pixels[i + 7]);
    i += 8;
  }
  while (i < end) {
    acc |= pixels[i++];
  }
  return acc != 0;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _rowNonZeroSimdUnchecked(
  Uint32List pixels,
  Int32x4List v4,
  int start,
  int end,
) {
  var i = start;
  var tail = 0;
  final alignEnd = (i + 3) & ~3;
  final headLimit = alignEnd < end ? alignEnd : end;
  while (i < headLimit) {
    tail |= pixels[i++];
  }
  var q = i >>> 2;
  final qEnd = end >>> 2;
  var acc = Int32x4(0, 0, 0, 0);
  final qEnd8 = qEnd - 7;
  while (q < qEnd8) {
    final t0 = v4[q] | v4[q + 1];
    final t1 = v4[q + 2] | v4[q + 3];
    final t2 = v4[q + 4] | v4[q + 5];
    final t3 = v4[q + 6] | v4[q + 7];
    acc |= (t0 | t1) | (t2 | t3);
    q += 8;
  }
  while (q < qEnd) {
    acc |= v4[q++];
  }
  i = q << 2;
  while (i < end) {
    tail |= pixels[i++];
  }
  return (acc.x | acc.y | acc.z | acc.w) != 0 || tail != 0;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
int _findMinXInRowUnchecked(Uint32List pixels, int rowStart, int minX) {
  var x = 0;
  final limit4 = minX - 3;
  while (x < limit4) {
    final p = rowStart + x;
    if (((pixels[p] | pixels[p + 1]) | (pixels[p + 2] | pixels[p + 3])) != 0) {
      if (pixels[p] != 0) return x;
      if (pixels[p + 1] != 0) return x + 1;
      if (pixels[p + 2] != 0) return x + 2;
      return x + 3;
    }
    x += 4;
  }
  while (x < minX) {
    if (pixels[rowStart + x] != 0) return x;
    x++;
  }
  return minX;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
int _findMaxXInRowUnchecked(
  Uint32List pixels,
  int rowStart,
  int width,
  int maxX,
) {
  var x = width - 1;
  final limit4 = maxX + 3;
  while (x > limit4) {
    final p = rowStart + x;
    if (((pixels[p] | pixels[p - 1]) | (pixels[p - 2] | pixels[p - 3])) != 0) {
      if (pixels[p] != 0) return x;
      if (pixels[p - 1] != 0) return x - 1;
      if (pixels[p - 2] != 0) return x - 2;
      return x - 3;
    }
    x -= 4;
  }
  while (x > maxX) {
    if (pixels[rowStart + x] != 0) return x;
    x--;
  }
  return maxX;
}

/// Monomorphic `Uint32List` tight non-zero bbox scanner for Web/Wasm & Dart VM.
({bool isEmpty, int minX, int minY, int maxX, int maxY}) findNonZeroBboxU32(
  Uint32List pixels,
  int width,
  int height, [
  int pixelOffset = 0,
]) {
  final pxCount = width * height;
  if (width <= 0 ||
      height <= 0 ||
      pixelOffset < 0 ||
      pixelOffset + pxCount > pixels.length) {
    return (isEmpty: true, minX: 0, minY: 0, maxX: 0, maxY: 0);
  }
  final v4 = !_isWeb && width >= 16 && (pixels.offsetInBytes & 15) == 0
      ? Int32x4List.view(
          pixels.buffer,
          pixels.offsetInBytes,
          pixels.length >>> 2,
        )
      : null;
  var minY = 0;
  while (minY < height) {
    final rowStart = pixelOffset + minY * width;
    final rowEnd = rowStart + width;
    final found = v4 != null
        ? _rowNonZeroSimdUnchecked(pixels, v4, rowStart, rowEnd)
        : _rowNonZeroU32Unchecked(pixels, rowStart, rowEnd);
    if (found) break;
    minY++;
  }
  if (minY == height) {
    return (isEmpty: true, minX: 0, minY: 0, maxX: 0, maxY: 0);
  }
  var maxY = height - 1;
  while (maxY > minY) {
    final rowStart = pixelOffset + maxY * width;
    final rowEnd = rowStart + width;
    final found = v4 != null
        ? _rowNonZeroSimdUnchecked(pixels, v4, rowStart, rowEnd)
        : _rowNonZeroU32Unchecked(pixels, rowStart, rowEnd);
    if (found) break;
    maxY--;
  }
  var minX = width - 1;
  var maxX = 0;
  for (var y = minY; y <= maxY; y++) {
    final rowStart = pixelOffset + y * width;
    if (minX > 0) {
      minX = _findMinXInRowUnchecked(pixels, rowStart, minX);
    }
    if (maxX < width - 1) {
      maxX = _findMaxXInRowUnchecked(pixels, rowStart, width, maxX);
    }
    if (minX == 0 && maxX == width - 1) break;
  }
  return (isEmpty: false, minX: minX, minY: minY, maxX: maxX, maxY: maxY);
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _rowNonZeroBytesUnchecked(Uint8List bgra, int start, int end) {
  var i = start;
  var acc = 0;
  final end8 = end - 7;
  while (i < end8) {
    acc |= (bgra[i] | bgra[i + 1]) | (bgra[i + 2] | bgra[i + 3]);
    acc |= (bgra[i + 4] | bgra[i + 5]) | (bgra[i + 6] | bgra[i + 7]);
    i += 8;
  }
  while (i < end) {
    acc |= bgra[i++];
  }
  return acc != 0;
}

/// Monomorphic `Uint8List` tight non-zero bbox scanner for Web/Wasm & Dart VM.
({bool isEmpty, int minX, int minY, int maxX, int maxY}) findNonZeroBboxBgra(
  Uint8List bgra,
  int width,
  int height,
) {
  final rowBytes = width << 2;
  if (width <= 0 || height <= 0 || bgra.length < rowBytes * height) {
    return (isEmpty: true, minX: 0, minY: 0, maxX: 0, maxY: 0);
  }
  if (!_isWeb && (bgra.offsetInBytes & 3) == 0) {
    final u32 = bgra.buffer.asUint32List(bgra.offsetInBytes, width * height);
    return findNonZeroBboxU32(u32, width, height);
  }
  var minY = 0;
  while (minY < height) {
    final start = minY * rowBytes;
    if (_rowNonZeroBytesUnchecked(bgra, start, start + rowBytes)) break;
    minY++;
  }
  if (minY == height) {
    return (isEmpty: true, minX: 0, minY: 0, maxX: 0, maxY: 0);
  }
  var maxY = height - 1;
  while (maxY > minY) {
    final start = maxY * rowBytes;
    if (_rowNonZeroBytesUnchecked(bgra, start, start + rowBytes)) break;
    maxY--;
  }
  var minX = width - 1;
  var maxX = 0;
  for (var y = minY; y <= maxY; y++) {
    final rowStart = y * rowBytes;
    for (var x = 0; x < minX; x++) {
      final p = rowStart + (x << 2);
      if ((bgra[p] | bgra[p + 1] | bgra[p + 2] | bgra[p + 3]) != 0) {
        minX = x;
        break;
      }
    }
    for (var x = width - 1; x > maxX; x--) {
      final p = rowStart + (x << 2);
      if ((bgra[p] | bgra[p + 1] | bgra[p + 2] | bgra[p + 3]) != 0) {
        maxX = x;
        break;
      }
    }
    if (minX == 0 && maxX == width - 1) break;
  }
  return (isEmpty: false, minX: minX, minY: minY, maxX: maxX, maxY: maxY);
}

void copyCroppedU32(
  Uint32List src,
  int srcBaseOffset,
  int srcStride,
  Uint32List dst,
  int dstBaseOffset,
  int dstStride,
  int cropX,
  int cropY,
  int cropW,
  int cropH,
) {
  for (var y = 0; y < cropH; y++) {
    final s = srcBaseOffset + (cropY + y) * srcStride + cropX;
    final d = dstBaseOffset + y * dstStride;
    dst.setRange(d, d + cropW, src, s);
  }
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _simdEqualChunkedUnchecked(Int32x4List va, Int32x4List vb, int count) {
  var i = 0;
  while (i + 256 <= count) {
    var acc = Int32x4(0, 0, 0, 0);
    final chunkEnd = i + 256;
    for (; i < chunkEnd; i += 8) {
      final t0 = (va[i] ^ vb[i]) | (va[i + 1] ^ vb[i + 1]);
      final t1 = (va[i + 2] ^ vb[i + 2]) | (va[i + 3] ^ vb[i + 3]);
      final t2 = (va[i + 4] ^ vb[i + 4]) | (va[i + 5] ^ vb[i + 5]);
      final t3 = (va[i + 6] ^ vb[i + 6]) | (va[i + 7] ^ vb[i + 7]);
      acc |= (t0 | t1) | (t2 | t3);
    }
    if ((acc.x | acc.y | acc.z | acc.w) != 0) return false;
  }
  var acc = Int32x4(0, 0, 0, 0);
  final end8 = count - 7;
  while (i < end8) {
    final t0 = (va[i] ^ vb[i]) | (va[i + 1] ^ vb[i + 1]);
    final t1 = (va[i + 2] ^ vb[i + 2]) | (va[i + 3] ^ vb[i + 3]);
    final t2 = (va[i + 4] ^ vb[i + 4]) | (va[i + 5] ^ vb[i + 5]);
    final t3 = (va[i + 6] ^ vb[i + 6]) | (va[i + 7] ^ vb[i + 7]);
    acc |= (t0 | t1) | (t2 | t3);
    i += 8;
  }
  while (i < count) {
    acc |= va[i] ^ vb[i];
    i++;
  }
  return (acc.x | acc.y | acc.z | acc.w) == 0;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _pixelsEqualU32Unchecked(
  Uint32List a,
  int aOffset,
  Uint32List b,
  int bOffset,
  int count,
) {
  var i = 0;
  while (i + 256 <= count) {
    var acc = 0;
    final chunkEnd = i + 256;
    for (; i < chunkEnd; i += 8) {
      final ai = aOffset + i;
      final bi = bOffset + i;
      acc |=
          ((a[ai] ^ b[bi]) | (a[ai + 1] ^ b[bi + 1])) |
          ((a[ai + 2] ^ b[bi + 2]) | (a[ai + 3] ^ b[bi + 3]));
      acc |=
          ((a[ai + 4] ^ b[bi + 4]) | (a[ai + 5] ^ b[bi + 5])) |
          ((a[ai + 6] ^ b[bi + 6]) | (a[ai + 7] ^ b[bi + 7]));
    }
    if (acc != 0) return false;
  }
  var acc = 0;
  final end8 = count - 7;
  while (i < end8) {
    final ai = aOffset + i;
    final bi = bOffset + i;
    acc |=
        ((a[ai] ^ b[bi]) | (a[ai + 1] ^ b[bi + 1])) |
        ((a[ai + 2] ^ b[bi + 2]) | (a[ai + 3] ^ b[bi + 3]));
    acc |=
        ((a[ai + 4] ^ b[bi + 4]) | (a[ai + 5] ^ b[bi + 5])) |
        ((a[ai + 6] ^ b[bi + 6]) | (a[ai + 7] ^ b[bi + 7]));
    i += 8;
  }
  while (i < count) {
    acc |= a[aOffset + i] ^ b[bOffset + i];
    i++;
  }
  return acc == 0;
}

bool pixelsEqualU32(
  Uint32List a,
  int aOffset,
  Uint32List b,
  int bOffset,
  int count,
) {
  if (count <= 0) return true;
  if (aOffset < 0 ||
      bOffset < 0 ||
      aOffset + count > a.length ||
      bOffset + count > b.length) {
    return false;
  }
  if (!_isWeb && count >= 16) {
    final aBytes = a.offsetInBytes + (aOffset << 2);
    final bBytes = b.offsetInBytes + (bOffset << 2);
    if ((aBytes & 15) == (bBytes & 15)) {
      final headBytes = (-aBytes) & 15;
      final head = headBytes >>> 2;
      if (head > 0 && !_pixelsEqualU32Unchecked(a, aOffset, b, bOffset, head)) {
        return false;
      }
      final vecCount = (count - head) >>> 2;
      if (vecCount > 0) {
        final va = a.buffer.asInt32x4List(aBytes + headBytes, vecCount);
        final vb = b.buffer.asInt32x4List(bBytes + headBytes, vecCount);
        if (!_simdEqualChunkedUnchecked(va, vb, vecCount)) return false;
      }
      final done = head + (vecCount << 2);
      if (done < count) {
        return _pixelsEqualU32Unchecked(
          a,
          aOffset + done,
          b,
          bOffset + done,
          count - done,
        );
      }
      return true;
    }
  }
  return _pixelsEqualU32Unchecked(a, aOffset, b, bOffset, count);
}

(int, int)? fingerprintCroppedU32Native(
  Uint32List src,
  int srcBaseOffset,
  int srcStride,
  int fullW,
  int fullH,
  int cropX,
  int cropY,
  int cropW,
  int cropH,
) => null;

({int writtenWords, int fpHi, int fpLo})? encodeRle32CroppedNative(
  Uint32List src,
  int srcBaseOffset,
  int srcStride,
  int fullW,
  int fullH,
  int cropX,
  int cropY,
  int cropW,
  int cropH,
  Uint32List dst,
  int dstCapWords, {
  required bool computeFp,
}) => null;

bool? decodeRle32StridedNative(
  Uint32List src,
  int srcWords,
  Uint32List dst,
  int dstBaseOffset,
  int dstStride,
  int dstX,
  int dstY,
  int cropW,
  int cropH,
) => null;

({int writtenBytes, int fpHi, int fpLo})? encodeFlqCroppedNative(
  Uint32List src,
  int srcBaseOffset,
  int srcStride,
  int fullW,
  int fullH,
  int cropX,
  int cropY,
  int cropW,
  int cropH,
  Uint8List dst,
  int dstCapBytes, {
  required bool computeFp,
}) => null;

bool? decodeFlqStridedNative(
  Uint8List src,
  int srcLen,
  Uint32List dst,
  int dstBaseOffset,
  int dstStride,
  int dstX,
  int dstY,
  int cropW,
  int cropH, {
  bool skipZeroRuns = false,
}) => null;

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _bytesEqualRangeUnchecked(Uint8List a, Uint8List b, int start, int end) {
  var i = start;
  while (i + 256 <= end) {
    var acc = 0;
    final chunkEnd = i + 256;
    for (; i < chunkEnd; i += 8) {
      acc |=
          ((a[i] ^ b[i]) | (a[i + 1] ^ b[i + 1])) |
          ((a[i + 2] ^ b[i + 2]) | (a[i + 3] ^ b[i + 3]));
      acc |=
          ((a[i + 4] ^ b[i + 4]) | (a[i + 5] ^ b[i + 5])) |
          ((a[i + 6] ^ b[i + 6]) | (a[i + 7] ^ b[i + 7]));
    }
    if (acc != 0) return false;
  }
  var acc = 0;
  final end8 = end - 7;
  while (i < end8) {
    acc |=
        ((a[i] ^ b[i]) | (a[i + 1] ^ b[i + 1])) |
        ((a[i + 2] ^ b[i + 2]) | (a[i + 3] ^ b[i + 3]));
    acc |=
        ((a[i + 4] ^ b[i + 4]) | (a[i + 5] ^ b[i + 5])) |
        ((a[i + 6] ^ b[i + 6]) | (a[i + 7] ^ b[i + 7]));
    i += 8;
  }
  while (i < end) {
    acc |= a[i] ^ b[i];
    i++;
  }
  return acc == 0;
}

bool bytesEqualU8(Uint8List a, Uint8List b, int len) {
  if (len <= 0) return true;
  if (a.length < len || b.length < len) return false;
  if (identical(a, b)) return true;
  if (!_isWeb && len >= 32) {
    final aOff = a.offsetInBytes;
    final bOff = b.offsetInBytes;
    if ((aOff & 15) == (bOff & 15)) {
      final head = (-aOff) & 15;
      if (head > 0 && !_bytesEqualRangeUnchecked(a, b, 0, head)) return false;
      final vecCount = (len - head) >>> 4;
      if (vecCount > 0) {
        final va = a.buffer.asInt32x4List(aOff + head, vecCount);
        final vb = b.buffer.asInt32x4List(bOff + head, vecCount);
        if (!_simdEqualChunkedUnchecked(va, vb, vecCount)) return false;
      }
      final done = head + (vecCount << 4);
      if (done < len) return _bytesEqualRangeUnchecked(a, b, done, len);
      return true;
    }
  }
  return _bytesEqualRangeUnchecked(a, b, 0, len);
}
