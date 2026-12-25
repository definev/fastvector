import 'dart:math' as math;
import 'dart:typed_data';

import '../platform/platform_stub.dart'
    if (dart.library.io) '../platform/platform_io.dart';
import 'cache_codec_stub.dart' if (dart.library.ffi) 'cache_codec_io.dart';
import 'flq.dart';
import 'lz4.dart';
import 'rle32.dart';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');
const _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');
const _isJs = _isWeb && !_isWasm;

/// Deterministic filename-safe cache key for `(contentKey, pixelSize, sourceFrameCount)`.
///
/// Keyed by the composition's source frame count (`1` when static, else
/// `composition.frameCount`) rather than the consumer's `maximumFrameRate` step
/// or `poster` mode, so poster (`frame 0`), 24 FPS, 30 FPS, and 60 FPS players
/// at the same pixel resolution share one `.flcache` file and RAM LRU slots.
String formatBitstreamEntryKey(
  String contentKey,
  int width,
  int height,
  int sourceFrameCount, [
  bool poster = false,
]) => '${contentKey}_${width}x${height}_f$sourceFrameCount';

/// Optional worker-local cache counters for experiments. A file open may come
/// from a read or a write.
final class BitstreamReadStats {
  int ramHits = 0, diskHits = 0, fileOpens = 0, fileEvictions = 0;
  int nativeDecodes = 0, dartDecodes = 0;
  int nativeEncodes = 0, dartEncodes = 0;
}

enum _RamCodec { empty, flq, rle32, rawU32 }

final class _RamPayloadBox {
  _RamPayloadBox({
    required this.codec,
    required this.words,
    required this.bytes,
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  final _RamCodec codec;
  final Uint32List words;
  final Uint8List bytes;
  final int minX;
  final int minY;
  final int maxX;
  final int maxY;
  int refs = 0;

  bool get isEmpty => codec == _RamCodec.empty;
  int get cropW => isEmpty ? 0 : (maxX - minX + 1);
  int get cropH => isEmpty ? 0 : (maxY - minY + 1);
  int get byteLength =>
      codec == _RamCodec.flq ? bytes.length : (words.length << 2);
}

/// Opaque handle returned by [BitstreamStore.peekRamFrame] for zero-copy
/// strided FLQ / FLR32 decoding straight into cropped union mini-strips.
final class RamFrameRef {
  RamFrameRef._(this._frame);

  final _RamFrame _frame;

  bool get isEmpty => _frame.box.isEmpty;
  int get minX => _frame.box.minX;
  int get minY => _frame.box.minY;
  int get maxX => _frame.box.maxX;
  int get maxY => _frame.box.maxY;
  int get cropW => _frame.box.cropW;
  int get cropH => _frame.box.cropH;
  int get fpHi => _frame.fpHi;
  int get fpLo => _frame.fpLo;
  Object get payloadIdentity => _frame.box;

  bool payloadEquals(RamFrameRef other) {
    final a = _frame.box;
    final b = other._frame.box;
    if (identical(a, b)) return true;
    if (a.codec != b.codec ||
        a.minX != b.minX ||
        a.minY != b.minY ||
        a.maxX != b.maxX ||
        a.maxY != b.maxY) {
      return false;
    }
    if (a.isEmpty) return true;
    if (!_isWeb && a.codec == _RamCodec.flq) {
      if (a.bytes.length != b.bytes.length) return false;
      return bytesEqualU8(a.bytes, b.bytes, a.bytes.length);
    }
    if (a.words.length != b.words.length) return false;
    return pixelsEqualU32(a.words, 0, b.words, 0, a.words.length);
  }
}

final class _RamFrame {
  _RamFrame({
    required this.entryKey,
    required this.frameIndex,
    required this.box,
    this.fpHi = 0,
    this.fpLo = 0,
    this.lastUsed = 0,
  });

  final String entryKey;
  final int frameIndex;
  final _RamPayloadBox box;
  int fpHi;
  int fpLo;
  int lastUsed;
  _RamFrame? lruPrev;
  _RamFrame? lruNext;
}

final class _RamEntry {
  _RamEntry(this.entryKey, int initialTotalFrames)
    : totalFrames = initialTotalFrames,
      dense = (initialTotalFrames > 0 && initialTotalFrames <= 1024)
          ? List<_RamFrame?>.filled(initialTotalFrames, null)
          : null,
      sparse = (initialTotalFrames <= 0 || initialTotalFrames > 1024)
          ? <int, _RamFrame>{}
          : null;

  final String entryKey;
  int totalFrames;
  List<_RamFrame?>? dense;
  Map<int, _RamFrame>? sparse;
  int cachedCount = 0;
  int ramBytes = 0;
  bool oversized = false;
  int lastHitClock = 0;
  int lastActivityClock = 0;
  int hitCount = 0;
  int _denseFirstHint = 0;

  bool get isComplete => totalFrames > 0 && cachedCount >= totalFrames;

  int get estimatedLoopBytes => totalFrames > 0 && cachedCount > 0
      ? (ramBytes * totalFrames) ~/ cachedCount
      : ramBytes;

  _RamFrame? getFrame(int index) {
    final d = dense;
    if (d != null) return index >= 0 && index < d.length ? d[index] : null;
    return sparse![index];
  }

  void setFrame(int index, _RamFrame frame) {
    final d = dense;
    if (d != null) {
      if (index >= 0 && index < d.length) {
        d[index] = frame;
        if (index < _denseFirstHint) _denseFirstHint = index;
        return;
      }
      final m = <int, _RamFrame>{};
      for (var i = 0; i < d.length; i++) {
        final f = d[i];
        if (f != null) m[i] = f;
      }
      m[index] = frame;
      dense = null;
      sparse = m;
      return;
    }
    sparse![index] = frame;
  }

  void clearSlot(int index) {
    final d = dense;
    if (d != null) {
      if (index >= 0 && index < d.length) {
        d[index] = null;
      }
    } else {
      sparse!.remove(index);
    }
  }

  _RamFrame? takeFirstFrame() {
    final d = dense;
    if (d != null) {
      for (var i = _denseFirstHint; i < d.length; i++) {
        final f = d[i];
        if (f != null) {
          _denseFirstHint = i;
          return f;
        }
      }
      _denseFirstHint = d.length;
      return null;
    }
    final s = sparse!;
    return s.isEmpty ? null : s.values.first;
  }
}

final class _OpenFlCacheFile {
  _OpenFlCacheFile({
    required this.entryKey,
    required this.path,
    required this.handle,
    required this.width,
    required this.height,
    required this.frameCount,
    required this.uncompressedFrameBytes,
    required this.poster,
    required this.completed,
    required this.writtenCount,
    required this.fileBytes,
    required this.offsets,
    required this.lengths,
    required this.metas,
  });

  final String entryKey;
  final String path;
  PlatformFileHandle handle;
  final int width;
  final int height;
  final int frameCount;
  final int uncompressedFrameBytes;
  final bool poster;
  bool completed;
  int writtenCount;
  int fileBytes;
  final Uint64List offsets;
  final Uint32List lengths;
  final Uint32List metas;
  int dirtySlotMin = -1;
  int dirtySlotMax = -1;
  bool dirtyHeader = false;
  bool syncedInBatch = false;

  int get payloadStart =>
      BitstreamStore.headerSize + frameCount * BitstreamStore.slotSize;
}

/// Worker-local compressed frame store combining an O(1) bounded compressed-RAM
/// LRU and append-only `*.flcache` disk files (`FLC1`) with CRC31 verification.
///
/// Each `.flcache` file has:
/// - 36-byte `FLC1` header (`magic`, `version`, `width`, `height`, `frameCount`,
///   `flags`, `writtenCount`, `uncompressedFrameBytes`, `rasterVersion`)
/// - `frameCount * 16`-byte frame index (`uint64 offset`, `uint32 storedLen`,
///   `uint32 (isRaw << 31) | crc31`)
/// - Append-only LZ4 (or raw when incompressible) premultiplied BGRA8888 frames.
class BitstreamStore {
  BitstreamStore({
    String? diskCacheDirectory,
    int maximumRamBytes = 4 * 1024 * 1024,
    this.maximumDiskBytes = 128 * 1024 * 1024,
    this.maximumOpenFiles = 16,
    this.rasterVersion = 1,
    this.useNativeDecoder = true,
    this.useNativeEncoder = true,
    this.computeFingerprints = true,
    this.readStats,
  }) : _maximumRamBytes = maximumRamBytes,
       _diskDir = (diskCacheDirectory == null || diskCacheDirectory.isEmpty)
           ? null
           : diskCacheDirectory {
    if (_diskDir != null && isDiskCacheSupported) {
      PlatformDiskFs.ensureDirectory(_diskDir!);
    }
  }

  static const int magic = 0x464C4331; // 'FLC1'
  // Storage container format version (independent of [rasterVersion]):
  // - v2: 32-byte header without rasterVersion.
  // - v3: 36-byte header adding explicit 4-byte rasterVersion at offset 32.
  static const int version = 3;
  static const int headerSize = 36;
  static const int slotSize = 16;
  // Each open file keeps a dense index in RAM as well as on disk.
  static const int _maximumIndexBytes = 256 * 1024;
  static const int flagCompleted = 1 << 0;
  static const int flagPoster = 1 << 1;

  static final Uint32List _crcTable = _buildCrc32Table();
  static final Uint32List _crcSlice8 = _buildCrc32Slice8(_crcTable);
  // Private monomorphic U8List scratch for dart2wasm so CRC31 / secondary hash
  // never dispatch through polymorphic Uint8List (which boxes every byte read
  // into a heap _BoxedInt when Uint8List views exist elsewhere in the app).
  static Uint8List _wasmReadScratch = Uint8List(0);

  static Uint32List _buildCrc32Table() {
    final table = Uint32List(256);
    for (var i = 0; i < 256; i++) {
      var c = i;
      for (var k = 0; k < 8; k++) {
        c = (c & 1) != 0 ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
      }
      table[i] = c;
    }
    return table;
  }

  static Uint32List _buildCrc32Slice8(Uint32List t0) {
    final flat = Uint32List(2048);
    flat.setRange(0, 256, t0);
    for (var i = 0; i < 256; i++) {
      var c = t0[i];
      for (var s = 1; s < 8; s++) {
        c = t0[c & 0xFF] ^ (c >>> 8);
        flat[(s << 8) | i] = c;
      }
    }
    return flat;
  }

  static int crc31(Uint8List data, int offset, int length) {
    var crc = 0xFFFFFFFF;
    final t = _crcSlice8;
    var i = offset;
    final end = offset + length;
    if (length >= 16) {
      if (_isWasm) {
        var buf = _wasmReadScratch;
        if (buf.length < length) {
          buf = _wasmReadScratch = Uint8List(length);
        }
        buf.setRange(0, length, data, offset);
        var p = 0;
        final end8 = length & ~7;
        while (p < end8) {
          final lo =
              (buf[p] |
                  (buf[p + 1] << 8) |
                  (buf[p + 2] << 16) |
                  (buf[p + 3] << 24)) ^
              crc;
          final hi =
              buf[p + 4] |
              (buf[p + 5] << 8) |
              (buf[p + 6] << 16) |
              (buf[p + 7] << 24);
          crc =
              t[1792 + (lo & 0xFF)] ^
              t[1536 + ((lo >>> 8) & 0xFF)] ^
              t[1280 + ((lo >>> 16) & 0xFF)] ^
              t[1024 + ((lo >>> 24) & 0xFF)] ^
              t[768 + (hi & 0xFF)] ^
              t[512 + ((hi >>> 8) & 0xFF)] ^
              t[256 + ((hi >>> 16) & 0xFF)] ^
              t[(hi >>> 24) & 0xFF];
          p += 8;
        }
        while (p < length) {
          crc = t[(crc ^ buf[p++]) & 0xFF] ^ (crc >>> 8);
        }
        return (crc ^ 0xFFFFFFFF) & 0x7FFFFFFF;
      } else {
        final bd = ByteData.sublistView(data, offset, end);
        var p = 0;
        final end8 = length & ~7;
        while (p < end8) {
          final lo = bd.getUint32(p, Endian.little) ^ crc;
          final hi = bd.getUint32(p + 4, Endian.little);
          crc =
              t[1792 + (lo & 0xFF)] ^
              t[1536 + ((lo >>> 8) & 0xFF)] ^
              t[1280 + ((lo >>> 16) & 0xFF)] ^
              t[1024 + ((lo >>> 24) & 0xFF)] ^
              t[768 + (hi & 0xFF)] ^
              t[512 + ((hi >>> 8) & 0xFF)] ^
              t[256 + ((hi >>> 16) & 0xFF)] ^
              t[(hi >>> 24) & 0xFF];
          p += 8;
        }
        i = offset + p;
      }
    }
    while (i < end) {
      crc = t[(crc ^ data[i++]) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0x7FFFFFFF;
  }

  static int _mul32(int a, int b) {
    if (!_isJs) return (a * b) & 0xFFFFFFFF;
    final lo = (a & 0xFFFF) * b;
    final hi = ((a >>> 16) * b) & 0xFFFF;
    return (lo + (hi << 16)) & 0xFFFFFFFF;
  }

  static int _rotl32(int x, int r) =>
      ((x << r) | (x >>> (32 - r))) & 0xFFFFFFFF;

  static int _secondaryHash32(
    Uint8List data,
    int offset,
    int length,
    bool isRaw,
  ) {
    var h = (0x9E3779B1 ^ length ^ (isRaw ? 0x517CC1B7 : 0)) & 0xFFFFFFFF;
    var i = offset;
    final end = offset + length;
    if (_isWasm && length >= 16) {
      var buf = _wasmReadScratch;
      if (buf.length < length) {
        buf = _wasmReadScratch = Uint8List(length);
      }
      buf.setRange(0, length, data, offset);
      final end4 = length & ~3;
      var p = 0;
      while (p < end4) {
        final word =
            buf[p] |
            (buf[p + 1] << 8) |
            (buf[p + 2] << 16) |
            (buf[p + 3] << 24);
        h = _mul32(
          _rotl32((h + _mul32(word, 0xC2B2AE3D)) & 0xFFFFFFFF, 17),
          0x27D4EB2F,
        );
        p += 4;
      }
      while (p < length) {
        h = _mul32(
          _rotl32((h + _mul32(buf[p], 0x165667B1)) & 0xFFFFFFFF, 11),
          0x9E3779B1,
        );
        p++;
      }
      h ^= h >>> 15;
      h = _mul32(h, 0x85EBCA77);
      h ^= h >>> 13;
      h = _mul32(h, 0xC2B2AE3D);
      h ^= h >>> 16;
      return h;
    }
    if (!_isWasm && length >= 16) {
      final bd = ByteData.sublistView(data, offset, end);
      final end4 = length & ~3;
      var p = 0;
      while (p < end4) {
        final word = bd.getUint32(p, Endian.little);
        h = _mul32(
          _rotl32((h + _mul32(word, 0xC2B2AE3D)) & 0xFFFFFFFF, 17),
          0x27D4EB2F,
        );
        p += 4;
      }
      i = offset + p;
    } else {
      final end4 = offset + (length & ~3);
      while (i < end4) {
        final word =
            data[i] |
            (data[i + 1] << 8) |
            (data[i + 2] << 16) |
            (data[i + 3] << 24);
        h = _mul32(
          _rotl32((h + _mul32(word, 0xC2B2AE3D)) & 0xFFFFFFFF, 17),
          0x27D4EB2F,
        );
        i += 4;
      }
    }
    while (i < end) {
      h = _mul32(
        _rotl32((h + _mul32(data[i], 0x165667B1)) & 0xFFFFFFFF, 11),
        0x9E3779B1,
      );
      i++;
    }
    h ^= h >>> 15;
    h = _mul32(h, 0x85EBCA77);
    h ^= h >>> 13;
    h = _mul32(h, 0xC2B2AE3D);
    h ^= h >>> 16;
    return h;
  }

  /// Combines a frame's CRC31 and an independent 32-bit multiplicative hash of
  /// its stored payload into a JS-safe 64-bit `(fpHi, fpLo)` fingerprint.
  /// Never returns `(0, 0)`, which is reserved for absent/disabled fingerprints.
  static (int, int) frameFingerprint(
    int crc31,
    Uint8List data,
    int offset,
    int length,
    bool isRaw,
  ) {
    final fpHi = (crc31 & 0x7FFFFFFF) | (isRaw ? 0x80000000 : 0);
    var fpLo = _secondaryHash32(data, offset, length, isRaw);
    if (fpHi == 0 && fpLo == 0) fpLo = 1;
    return (fpHi, fpLo);
  }

  /// Folds one slot's 64-bit fingerprint into a running strip fingerprint.
  static (int, int) mixStripFingerprint(
    int hi,
    int lo,
    int slotHi,
    int slotLo,
  ) {
    var nextHi = _rotl32(_mul32((hi ^ slotHi) & 0xFFFFFFFF, 0x85EBCA77), 13);
    var nextLo = _rotl32(_mul32((lo ^ slotLo) & 0xFFFFFFFF, 0xC2B2AE3D), 17);
    nextHi = _mul32((nextHi + nextLo) & 0xFFFFFFFF, 0x27D4EB2F);
    nextLo = _mul32((nextLo ^ (nextHi >>> 16)) & 0xFFFFFFFF, 0x165667B1);
    return (nextHi, nextLo);
  }

  /// Finalizes a multi-slot strip fingerprint, avoiding the `(0, 0)` sentinel.
  static (int, int) finalizeStripFingerprint(int hi, int lo, int count) {
    var nextHi = (hi ^ count) & 0xFFFFFFFF;
    var nextLo = (lo + _mul32(count, 0x9E3779B1)) & 0xFFFFFFFF;
    nextHi ^= nextHi >>> 15;
    nextHi = _mul32(nextHi, 0x85EBCA77);
    nextHi ^= nextHi >>> 13;
    nextLo ^= nextLo >>> 16;
    nextLo = _mul32(nextLo, 0xC2B2AE3D);
    nextLo ^= nextLo >>> 15;
    if (nextHi == 0 && nextLo == 0) nextLo = 1;
    return (nextHi, nextLo);
  }

  String? _diskDir;
  int _maximumRamBytes;
  int get maximumRamBytes => _maximumRamBytes;
  set maximumRamBytes(int value) {
    _maximumRamBytes = value;
    _makeRamRoom(0);
  }

  final int maximumOpenFiles;
  int maximumDiskBytes;

  /// Raster semantics version persisted in the `.flcache` header, independent
  /// of the storage container format [version]. Files written with a different
  /// [rasterVersion] are cleanly invalidated and rebuilt on open.
  final int rasterVersion;

  /// Experimental FLC1 decode into caller-owned bytes. Unsupported targets
  /// and frames above the native leaf-call limit keep the Dart path.
  final bool useNativeDecoder;

  /// Experimental byte-compatible LZ4/CRC encoder for short VM leaf calls.
  /// Unsupported targets and frames above 256 KiB use the Dart encoder.
  final bool useNativeEncoder;

  /// Whether to compute 64-bit upload deduplication fingerprints on cache hits/writes.
  bool computeFingerprints;

  final BitstreamReadStats? readStats;

  final _ramEntries = <String, _RamEntry>{};
  final _oversizedEntries = <String>{};
  _RamFrame? _lruHead;
  _RamFrame? _lruTail;
  int _ramBytes = 0;
  int _ramClock = 0;
  int _diskBatchDepth = 0;
  int lastFrameFpHi = 0;
  int lastFrameFpLo = 0;
  bool lastFrameHasBbox = false;
  bool lastFrameIsEmpty = false;
  int lastFrameMinX = 0;
  int lastFrameMinY = 0;
  int lastFrameMaxX = 0;
  int lastFrameMaxY = 0;
  static const int _defaultIoScratchBytes = 64 * 1024;
  static const int _softIoScratchLimit = 512 * 1024;

  final _openFiles = <String, _OpenFlCacheFile>{};
  final _headerScratch = Uint8List(headerSize);
  final _slotScratch = Uint8List(slotSize);
  Uint8List _ioScratch = Uint8List(_defaultIoScratchBytes);
  Uint32List _rleScratch = Uint32List(0);
  Uint8List _flqScratch = Uint8List(0);
  Uint32List _u32Scratch = Uint32List(0);
  Uint8List _u8DiskScratch = Uint8List(0);
  int _smallIoCount = 0;
  static final Uint32List _emptyWords = Uint32List(0);
  static final Uint8List _emptyBytes = Uint8List(0);

  int recoveredCorruptions = 0;
  int get ramBytes => _ramBytes;

  void beginDiskBatch() {
    _diskBatchDepth++;
  }

  void endDiskBatch() {
    if (_diskBatchDepth <= 0) return;
    _diskBatchDepth--;
    if (_diskBatchDepth > 0) return;
    for (final file in _openFiles.values) {
      _flushOpenFileBatch(file);
    }
  }

  /// True when every frame of [entryKey] can be read back without the
  /// compiled scene, either from compressed RAM or a completed disk file.
  bool hasAllFrames(String entryKey, int totalFrames) {
    if (totalFrames <= 0) return false;
    final cached = _ramEntries[entryKey];
    if (cached != null && cached.cachedCount >= totalFrames) return true;
    final file = _openFiles[entryKey];
    return file != null &&
        ((file.poster && totalFrames == 1 && file.writtenCount >= 1) ||
            (file.completed &&
                file.frameCount == totalFrames &&
                file.writtenCount >= totalFrames));
  }

  String? get diskCacheDirectory => _diskDir;

  void setDiskDirectory(String? dir) {
    final next = (dir == null || dir.isEmpty) ? null : dir;
    if (next == _diskDir) return;
    closeOpenFiles();
    _diskDir = next;
    if (next != null && isDiskCacheSupported) {
      PlatformDiskFs.ensureDirectory(next);
    }
  }

  Uint8List _ensureIoScratch(int needed) {
    if (_ioScratch.length >= needed) return _ioScratch;
    var next = _ioScratch.length;
    while (next < needed) {
      next *= 2;
    }
    _smallIoCount = 0;
    return _ioScratch = Uint8List(next);
  }

  void _recordIoUse(int usedBytes) {
    final wasmOversized =
        _isWasm && _wasmReadScratch.length > _softIoScratchLimit;
    if (_ioScratch.length <= _softIoScratchLimit && !wasmOversized) {
      _smallIoCount = 0;
      return;
    }
    if (usedBytes <= _defaultIoScratchBytes) {
      if (++_smallIoCount >= 16) {
        if (_ioScratch.length > _defaultIoScratchBytes) {
          _ioScratch = Uint8List(_defaultIoScratchBytes);
        }
        if (wasmOversized) {
          _wasmReadScratch = Uint8List(0);
        }
        _smallIoCount = 0;
      }
    } else {
      _smallIoCount = 0;
    }
  }

  Uint32List _ensureRleScratch(int neededWords) {
    if (_rleScratch.length >= neededWords) return _rleScratch;
    var next = math.max(16384, _rleScratch.length);
    while (next < neededWords) {
      next *= 2;
    }
    return _rleScratch = Uint32List(next);
  }

  Uint8List _ensureFlqScratch(int neededBytes) {
    if (_flqScratch.length >= neededBytes) return _flqScratch;
    var next = math.max(_defaultIoScratchBytes, _flqScratch.length);
    while (next < neededBytes) {
      next *= 2;
    }
    return _flqScratch = Uint8List(next);
  }

  Uint32List _ensureU32Scratch(int neededWords) {
    if (_u32Scratch.length >= neededWords) return _u32Scratch;
    var next = math.max(16384, _u32Scratch.length);
    while (next < neededWords) {
      next *= 2;
    }
    return _u32Scratch = Uint32List(next);
  }

  Uint8List _ensureU8DiskScratch(int neededBytes) {
    if (_u8DiskScratch.length >= neededBytes) return _u8DiskScratch;
    var next = math.max(_defaultIoScratchBytes, _u8DiskScratch.length);
    while (next < neededBytes) {
      next *= 2;
    }
    return _u8DiskScratch = Uint8List(next);
  }

  static void _packU8ToU32(Uint8List src, int pxCount, Uint32List dst) {
    var bp = 0;
    for (var i = 0; i < pxCount; i++) {
      dst[i] =
          src[bp] |
          (src[bp + 1] << 8) |
          (src[bp + 2] << 16) |
          (src[bp + 3] << 24);
      bp += 4;
    }
  }

  static void _unpackU32ToU8(Uint32List src, int pxCount, Uint8List dst) {
    var bp = 0;
    for (var i = 0; i < pxCount; i++) {
      final v = src[i];
      dst[bp] = v;
      dst[bp + 1] = v >>> 8;
      dst[bp + 2] = v >>> 16;
      dst[bp + 3] = v >>> 24;
      bp += 4;
    }
  }

  void shrinkScratch([int targetCapacity = _defaultIoScratchBytes]) {
    _smallIoCount = 0;
    if (_ioScratch.length > targetCapacity) {
      _ioScratch = Uint8List(targetCapacity);
    }
    final targetWords = targetCapacity >> 2;
    if (_rleScratch.length > targetWords) {
      _rleScratch = Uint32List(0);
    }
    if (_flqScratch.length > targetCapacity) {
      _flqScratch = Uint8List(0);
    }
    if (_u32Scratch.length > targetWords) {
      _u32Scratch = Uint32List(0);
    }
    if (_u8DiskScratch.length > targetCapacity) {
      _u8DiskScratch = Uint8List(0);
    }
    if (_isWasm) {
      if (_wasmReadScratch.length > targetCapacity) {
        _wasmReadScratch = Uint8List(0);
      }
      Lz4Codec.shrinkWasmScratch(targetCapacity);
      Rle32Codec.shrinkWasmScratch(targetCapacity);
    }
  }

  _OpenFlCacheFile? _lookupOpenFile(
    String entryKey,
    int width,
    int height,
    int frameCount,
    bool poster,
  ) {
    final existing = _openFiles.remove(entryKey);
    if (existing == null) return null;
    if (existing.width == width &&
        existing.height == height &&
        existing.frameCount == frameCount) {
      _openFiles[entryKey] = existing;
      return existing;
    }
    try {
      existing.handle.close();
    } catch (_) {}
    return null;
  }

  /// O(1) peek into L1 RAM without decoding pixels. Returns null on RAM miss
  /// or if fingerprints are enabled and this frame does not yet have one cached.
  RamFrameRef? peekRamFrame(String entryKey, int frameIndex) {
    final entry = _ramEntries[entryKey];
    final ram = entry?.getFrame(frameIndex);
    if (ram == null) return null;
    if (computeFingerprints && ram.fpHi == 0 && ram.fpLo == 0) return null;
    return RamFrameRef._(ram);
  }

  /// Decodes a previously peeked L1 RAM frame directly into a strided `Uint32List`
  /// destination sub-rectangle `[dstY..dstY+cropH) × [dstX..dstX+cropW)` inside
  /// `dst + dstBaseOffset`. Caller must zero-fill any margin pixels outside the
  /// frame's tight crop box when `dstStride > cropW` or the strip crop is larger.
  bool decodeRamFrameStrided(
    RamFrameRef ref, {
    required Uint32List dst,
    required int dstBaseOffset,
    required int dstStride,
    required int dstX,
    required int dstY,
    bool skipZeroRuns = false,
  }) {
    final ram = ref._frame;
    _lruTouch(ram);
    final ok = _decodeRamBoxStrided(
      ram.box,
      dst,
      dstBaseOffset,
      dstStride,
      dstX,
      dstY,
      skipZeroRuns: skipZeroRuns,
    );
    if (ok) {
      readStats?.ramHits++;
      lastFrameFpHi = computeFingerprints ? ram.fpHi : 0;
      lastFrameFpLo = computeFingerprints ? ram.fpLo : 0;
      lastFrameHasBbox = true;
      lastFrameIsEmpty = ram.box.isEmpty;
      lastFrameMinX = ram.box.minX;
      lastFrameMinY = ram.box.minY;
      lastFrameMaxX = ram.box.maxX;
      lastFrameMaxY = ram.box.maxY;
      return true;
    }
    _removeRamFrame(ram);
    return false;
  }

  /// Decodes a previously peeked L1 RAM frame directly into a strided BGRA8888
  /// `Uint8List` sub-rectangle without touching an intermediate `Uint32List`.
  bool decodeRamFrameStridedToBytes(
    RamFrameRef ref, {
    required Uint8List dstBytes,
    required int dstBasePx,
    required int dstStridePx,
    required int dstX,
    required int dstY,
    bool skipZeroRuns = false,
  }) {
    final ram = ref._frame;
    _lruTouch(ram);
    final box = ram.box;
    final bool ok;
    if (box.isEmpty) {
      ok = true;
    } else if (!_isWeb && box.codec == _RamCodec.flq) {
      final tmp = _ensureU32Scratch(box.cropW * box.cropH);
      ok = _decodeRamBoxStrided(box, tmp, 0, box.cropW, 0, 0);
      if (ok) {
        Rle32Codec.unpackRawCroppedToBytes(
          tmp,
          dstBytes,
          dstBasePx,
          dstStridePx,
          dstX,
          dstY,
          box.cropW,
          box.cropH,
        );
      }
    } else if (box.codec == _RamCodec.rawU32) {
      Rle32Codec.unpackRawCroppedToBytes(
        box.words,
        dstBytes,
        dstBasePx,
        dstStridePx,
        dstX,
        dstY,
        box.cropW,
        box.cropH,
      );
      ok = true;
    } else {
      readStats?.dartDecodes++;
      ok = Rle32Codec.decodeStridedToBytes(
        box.words,
        box.words.length,
        dstBytes,
        dstBasePx,
        dstStridePx,
        dstX,
        dstY,
        box.cropW,
        box.cropH,
        skipZeroRuns: skipZeroRuns,
      );
    }
    if (ok) {
      readStats?.ramHits++;
      lastFrameFpHi = computeFingerprints ? ram.fpHi : 0;
      lastFrameFpLo = computeFingerprints ? ram.fpLo : 0;
      lastFrameHasBbox = true;
      lastFrameIsEmpty = box.isEmpty;
      lastFrameMinX = box.minX;
      lastFrameMinY = box.minY;
      lastFrameMaxX = box.maxX;
      lastFrameMaxY = box.maxY;
      return true;
    }
    _removeRamFrame(ram);
    return false;
  }

  bool _decodeRamBoxStrided(
    _RamPayloadBox box,
    Uint32List dst,
    int dstBaseOffset,
    int dstStride,
    int dstX,
    int dstY, {
    bool skipZeroRuns = false,
  }) {
    if (box.isEmpty) return true;
    final cropW = box.cropW;
    final cropH = box.cropH;
    if (box.codec == _RamCodec.rawU32) {
      if (dstX == 0 && dstStride == cropW) {
        final start = dstBaseOffset + dstY * dstStride;
        dst.setRange(start, start + box.words.length, box.words);
      } else {
        copyCroppedU32(
          box.words,
          0,
          cropW,
          dst,
          dstBaseOffset + dstY * dstStride + dstX,
          dstStride,
          0,
          0,
          cropW,
          cropH,
        );
      }
      return true;
    }
    if (!_isWeb && box.codec == _RamCodec.flq) {
      if (useNativeDecoder) {
        final decoded = decodeFlqStridedNative(
          box.bytes,
          box.bytes.length,
          dst,
          dstBaseOffset,
          dstStride,
          dstX,
          dstY,
          cropW,
          cropH,
          skipZeroRuns: skipZeroRuns,
        );
        if (decoded != null) {
          readStats?.nativeDecodes++;
          return decoded;
        }
      }
      readStats?.dartDecodes++;
      return FlqCodec.decodeStrided(
        box.bytes,
        box.bytes.length,
        dst,
        dstBaseOffset,
        dstStride,
        dstX,
        dstY,
        cropW,
        cropH,
        skipZeroRuns: skipZeroRuns,
      );
    }
    if (useNativeDecoder) {
      final decoded = decodeRle32StridedNative(
        box.words,
        box.words.length,
        dst,
        dstBaseOffset,
        dstStride,
        dstX,
        dstY,
        cropW,
        cropH,
      );
      if (decoded != null) {
        readStats?.nativeDecodes++;
        return decoded;
      }
    }
    readStats?.dartDecodes++;
    return Rle32Codec.decodeStrided(
      box.words,
      box.words.length,
      dst,
      dstBaseOffset,
      dstStride,
      dstX,
      dstY,
      cropW,
      cropH,
      skipZeroRuns: skipZeroRuns,
    );
  }

  ({
    _RamCodec codec,
    Uint32List words,
    Uint8List bytes,
    int fpHi,
    int fpLo,
    int minX,
    int minY,
    int maxX,
    int maxY,
  })
  _encodeCroppedRamPayload({
    required Uint32List srcPixels,
    required int srcBaseOffset,
    required int width,
    required int height,
    required ({bool isEmpty, int minX, int minY, int maxX, int maxY}) bbox,
  }) {
    if (bbox.isEmpty) {
      final (fpHi, fpLo) = computeFingerprints
          ? Rle32Codec.fingerprintCropped(null, 0, 0, width, height, 0, 0, 0, 0)
          : (0, 0);
      return (
        codec: _RamCodec.empty,
        words: _emptyWords,
        bytes: _emptyBytes,
        fpHi: fpHi,
        fpLo: fpLo,
        minX: 0,
        minY: 0,
        maxX: 0,
        maxY: 0,
      );
    }
    final cropX = bbox.minX;
    final cropY = bbox.minY;
    final cropW = bbox.maxX - bbox.minX + 1;
    final cropH = bbox.maxY - bbox.minY + 1;
    final cropPixels = cropW * cropH;

    if (maximumRamBytes <= 0) {
      var fpHi = 0;
      var fpLo = 0;
      if (computeFingerprints) {
        final nativeFp = useNativeEncoder
            ? fingerprintCroppedU32Native(
                srcPixels,
                srcBaseOffset,
                width,
                width,
                height,
                cropX,
                cropY,
                cropW,
                cropH,
              )
            : null;
        (fpHi, fpLo) =
            nativeFp ??
            Rle32Codec.fingerprintCropped(
              srcPixels,
              srcBaseOffset,
              width,
              width,
              height,
              cropX,
              cropY,
              cropW,
              cropH,
            );
      }
      return (
        codec: _RamCodec.empty,
        words: _emptyWords,
        bytes: _emptyBytes,
        fpHi: fpHi,
        fpLo: fpLo,
        minX: bbox.minX,
        minY: bbox.minY,
        maxX: bbox.maxX,
        maxY: bbox.maxY,
      );
    }

    // Native (iOS/Android/macOS/Windows/Linux): use FLQ (Cropped QOI +
    // PrevRow + LongRun), which achieves 22-31% smaller L1 RAM than LZ4 AND
    // ~2x faster encode/strided-decode without thrashing tight RAM budgets.
    // Web (dart2wasm / dart2js): keep word-aligned FLR32 with monomorphic
    // direct-to-bytes decoding (1.3x-5.8x faster than LZ4 on WasmGC).
    if (!_isWeb) {
      final cropBytes = cropPixels << 2;
      final flqDst = _ensureFlqScratch(cropBytes);
      final nativeFlq = useNativeEncoder
          ? encodeFlqCroppedNative(
              srcPixels,
              srcBaseOffset,
              width,
              width,
              height,
              cropX,
              cropY,
              cropW,
              cropH,
              flqDst,
              cropBytes,
              computeFp: computeFingerprints,
            )
          : null;
      final int writtenBytes;
      final int fpHi;
      final int fpLo;
      if (nativeFlq != null) {
        readStats?.nativeEncodes++;
        writtenBytes = nativeFlq.writtenBytes;
        fpHi = nativeFlq.fpHi;
        fpLo = nativeFlq.fpLo;
      } else {
        readStats?.dartEncodes++;
        final res = FlqCodec.encodeCropped(
          srcPixels,
          srcBaseOffset,
          width,
          width,
          height,
          cropX,
          cropY,
          cropW,
          cropH,
          flqDst,
          cropBytes,
          computeFp: computeFingerprints,
        );
        writtenBytes = res.writtenBytes;
        fpHi = res.fpHi;
        fpLo = res.fpLo;
      }
      if (writtenBytes > 0 && writtenBytes < cropBytes) {
        final copy = Uint8List(writtenBytes)..setRange(0, writtenBytes, flqDst);
        return (
          codec: _RamCodec.flq,
          words: _emptyWords,
          bytes: copy,
          fpHi: fpHi,
          fpLo: fpLo,
          minX: bbox.minX,
          minY: bbox.minY,
          maxX: bbox.maxX,
          maxY: bbox.maxY,
        );
      }
      final rawCopy = Uint32List(cropPixels);
      copyCroppedU32(
        srcPixels,
        srcBaseOffset,
        width,
        rawCopy,
        0,
        cropW,
        cropX,
        cropY,
        cropW,
        cropH,
      );
      return (
        codec: _RamCodec.rawU32,
        words: rawCopy,
        bytes: _emptyBytes,
        fpHi: fpHi,
        fpLo: fpLo,
        minX: bbox.minX,
        minY: bbox.minY,
        maxX: bbox.maxX,
        maxY: bbox.maxY,
      );
    }

    final dst = _ensureRleScratch(cropPixels);
    readStats?.dartEncodes++;
    final res = Rle32Codec.encodeCropped(
      srcPixels,
      srcBaseOffset,
      width,
      width,
      height,
      cropX,
      cropY,
      cropW,
      cropH,
      dst,
      cropPixels,
      computeFp: computeFingerprints,
    );
    final writtenWords = res.writtenWords;
    final fpHi = res.fpHi;
    final fpLo = res.fpLo;

    if (writtenWords > 0 && writtenWords < cropPixels) {
      final copy = Uint32List(writtenWords)..setRange(0, writtenWords, dst);
      return (
        codec: _RamCodec.rle32,
        words: copy,
        bytes: _emptyBytes,
        fpHi: fpHi,
        fpLo: fpLo,
        minX: bbox.minX,
        minY: bbox.minY,
        maxX: bbox.maxX,
        maxY: bbox.maxY,
      );
    }
    final rawCopy = Uint32List(cropPixels);
    copyCroppedU32(
      srcPixels,
      srcBaseOffset,
      width,
      rawCopy,
      0,
      cropW,
      cropX,
      cropY,
      cropW,
      cropH,
    );
    return (
      codec: _RamCodec.rawU32,
      words: rawCopy,
      bytes: _emptyBytes,
      fpHi: fpHi,
      fpLo: fpLo,
      minX: bbox.minX,
      minY: bbox.minY,
      maxX: bbox.maxX,
      maxY: bbox.maxY,
    );
  }

  /// Reads `[frameIndex]` from L1 Cropped FLR32 RAM or L2 `.flcache` disk
  /// directly into `dstPixels[dstBaseOffset .. dstBaseOffset + width * height)`.
  bool tryReadFrameU32({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint32List dstPixels,
    int dstBaseOffset = 0,
  }) {
    lastFrameFpHi = 0;
    lastFrameFpLo = 0;
    lastFrameHasBbox = false;
    lastFrameIsEmpty = false;
    lastFrameMinX = 0;
    lastFrameMinY = 0;
    lastFrameMaxX = 0;
    lastFrameMaxY = 0;
    final expectedPx = width * height;
    if (frameIndex < 0 ||
        frameIndex >= totalFrames ||
        dstBaseOffset < 0 ||
        dstBaseOffset + expectedPx > dstPixels.length) {
      return false;
    }

    // 1. Hot L1 Cropped FLQ / FLR32 RAM LRU check.
    final entry = _ramEntries[entryKey];
    final ram = entry?.getFrame(frameIndex);
    if (ram != null) {
      _lruTouch(ram);
      final box = ram.box;
      final preZeroed = box.isEmpty || box.cropW < width || box.cropH < height;
      if (preZeroed) {
        Rle32Codec.zeroFillU32(dstPixels, dstBaseOffset, expectedPx);
      }
      if (_decodeRamBoxStrided(
        box,
        dstPixels,
        dstBaseOffset,
        width,
        box.minX,
        box.minY,
        skipZeroRuns: preZeroed,
      )) {
        readStats?.ramHits++;
        if (computeFingerprints) {
          if (ram.fpHi == 0 && ram.fpLo == 0) {
            final (fpHi, fpLo) = box.isEmpty
                ? Rle32Codec.fingerprintCropped(
                    null,
                    0,
                    0,
                    width,
                    height,
                    0,
                    0,
                    0,
                    0,
                  )
                : (fingerprintCroppedU32Native(
                        dstPixels,
                        dstBaseOffset,
                        width,
                        width,
                        height,
                        box.minX,
                        box.minY,
                        box.cropW,
                        box.cropH,
                      ) ??
                      Rle32Codec.fingerprintCropped(
                        dstPixels,
                        dstBaseOffset,
                        width,
                        width,
                        height,
                        box.minX,
                        box.minY,
                        box.cropW,
                        box.cropH,
                      ));
            ram.fpHi = fpHi;
            ram.fpLo = fpLo;
          }
          lastFrameFpHi = ram.fpHi;
          lastFrameFpLo = ram.fpLo;
        }
        lastFrameHasBbox = true;
        lastFrameIsEmpty = box.isEmpty;
        lastFrameMinX = box.minX;
        lastFrameMinY = box.minY;
        lastFrameMaxX = box.maxX;
        lastFrameMaxY = box.maxY;
        return true;
      }
      _removeRamFrame(ram);
    }

    // 2. L2 Disk `.flcache` v3 check (full-frame LZ4 + CRC31 -> promote Cropped FLR32).
    final dir = _diskDir;
    if (dir == null || !isDiskCacheSupported) return false;
    final expectedBytes = expectedPx << 2;
    final dstBytes = !_isWasm
        ? Uint8List.sublistView(
            dstPixels,
            dstBaseOffset,
            dstBaseOffset + expectedPx,
          )
        : _ensureU8DiskScratch(expectedBytes);
    final ok = _readDiskSlotIntoBytes(
      entryKey: entryKey,
      width: width,
      height: height,
      totalFrames: totalFrames,
      poster: poster,
      frameIndex: frameIndex,
      dstBgra: dstBytes,
      expectedBytes: expectedBytes,
    );
    if (!ok) return false;
    if (_isWasm) {
      _packU8ToU32(dstBytes, expectedPx, dstPixels);
    }
    final bbox = findNonZeroBboxU32(dstPixels, width, height, dstBaseOffset);
    final promoted = _encodeCroppedRamPayload(
      srcPixels: dstPixels,
      srcBaseOffset: dstBaseOffset,
      width: width,
      height: height,
      bbox: bbox,
    );
    if (maximumRamBytes > 0) {
      _putRamBox(
        entryKey: entryKey,
        frameIndex: frameIndex,
        totalFrames: totalFrames,
        codec: promoted.codec,
        words: promoted.words,
        bytes: promoted.bytes,
        minX: promoted.minX,
        minY: promoted.minY,
        maxX: promoted.maxX,
        maxY: promoted.maxY,
        fpHi: promoted.fpHi,
        fpLo: promoted.fpLo,
      );
    }
    lastFrameFpHi = promoted.fpHi;
    lastFrameFpLo = promoted.fpLo;
    lastFrameHasBbox = true;
    lastFrameIsEmpty = bbox.isEmpty;
    lastFrameMinX = bbox.minX;
    lastFrameMinY = bbox.minY;
    lastFrameMaxX = bbox.maxX;
    lastFrameMaxY = bbox.maxY;
    readStats?.diskHits++;
    return true;
  }

  bool _readDiskSlotIntoBytes({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint8List dstBgra,
    required int expectedBytes,
  }) {
    final file = _openOrCreateFile(
      entryKey: entryKey,
      width: width,
      height: height,
      frameCount: totalFrames,
      poster: poster,
      createIfMissing: false,
    );
    if (file == null) return false;

    final offset = file.offsets[frameIndex];
    if (offset == 0) return false;
    final storedLen = file.lengths[frameIndex];
    final meta = file.metas[frameIndex];
    final isRaw = (meta >>> 31) != 0;
    final expectedCrc = meta & 0x7FFFFFFF;
    if (offset < file.payloadStart ||
        storedLen <= 0 ||
        storedLen > expectedBytes) {
      _resetCorruptFile(file);
      return false;
    }

    final buf = _ensureIoScratch(storedLen);
    try {
      if (offset > file.handle.length - storedLen ||
          !file.handle.readExactAt(offset, buf, storedLen)) {
        _resetCorruptFile(file);
        return false;
      }
    } catch (_) {
      _resetCorruptFile(file);
      return false;
    }

    if (!_decodePayload(
      buf,
      0,
      storedLen,
      isRaw,
      dstBgra,
      expectedBytes,
      expectedCrc: expectedCrc,
    )) {
      _resetCorruptFile(file);
      return false;
    }
    _recordIoUse(storedLen);
    return true;
  }

  /// Tries to read and decode `[frameIndex]` from L1 Cropped FLR32 RAM or L2
  /// disk `.flcache` into `dstBgra[0 .. width * height * 4)`. Returns `true` on hit.
  bool tryReadFrame({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint8List dstBgra,
  }) {
    final expectedPx = width * height;
    final expectedBytes = expectedPx << 2;
    if (frameIndex < 0 ||
        frameIndex >= totalFrames ||
        dstBgra.length < expectedBytes) {
      lastFrameFpHi = 0;
      lastFrameFpLo = 0;
      lastFrameHasBbox = false;
      return false;
    }
    if (!_isWasm && (dstBgra.offsetInBytes & 3) == 0) {
      final dstU32 = dstBgra.buffer.asUint32List(
        dstBgra.offsetInBytes,
        expectedPx,
      );
      return tryReadFrameU32(
        entryKey: entryKey,
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: poster,
        frameIndex: frameIndex,
        dstPixels: dstU32,
      );
    }
    // Direct-to-bytes L1 RAM fast path (zero intermediate Uint32List and zero
    // full-frame unpack on dart2wasm or unaligned byte buffers).
    final entry = _ramEntries[entryKey];
    final ram = entry?.getFrame(frameIndex);
    if (ram != null && ram.box.codec != _RamCodec.flq) {
      _lruTouch(ram);
      final box = ram.box;
      final preZero = box.isEmpty || box.cropW < width || box.cropH < height;
      var ok = true;
      if (box.isEmpty) {
        Rle32Codec.zeroFillBytes(dstBgra, 0, expectedBytes);
      } else if (box.codec == _RamCodec.rawU32) {
        Rle32Codec.unpackRawCroppedToBytes(
          box.words,
          dstBgra,
          0,
          width,
          box.minX,
          box.minY,
          box.cropW,
          box.cropH,
          totalDstBytes: expectedBytes,
          preZeroTotal: preZero,
        );
      } else {
        readStats?.dartDecodes++;
        ok = Rle32Codec.decodeStridedToBytes(
          box.words,
          box.words.length,
          dstBgra,
          0,
          width,
          box.minX,
          box.minY,
          box.cropW,
          box.cropH,
          totalDstBytes: expectedBytes,
          preZeroTotal: preZero,
          skipZeroRuns: preZero,
        );
      }
      if (ok) {
        readStats?.ramHits++;
        if (computeFingerprints) {
          if (ram.fpHi == 0 && ram.fpLo == 0) {
            final tmpU32 = _ensureU32Scratch(expectedPx);
            _packU8ToU32(dstBgra, expectedPx, tmpU32);
            final (fpHi, fpLo) = box.isEmpty
                ? Rle32Codec.fingerprintCropped(
                    null,
                    0,
                    0,
                    width,
                    height,
                    0,
                    0,
                    0,
                    0,
                  )
                : Rle32Codec.fingerprintCropped(
                    tmpU32,
                    0,
                    width,
                    width,
                    height,
                    box.minX,
                    box.minY,
                    box.cropW,
                    box.cropH,
                  );
            ram.fpHi = fpHi;
            ram.fpLo = fpLo;
          }
          lastFrameFpHi = ram.fpHi;
          lastFrameFpLo = ram.fpLo;
        }
        lastFrameHasBbox = true;
        lastFrameIsEmpty = box.isEmpty;
        lastFrameMinX = box.minX;
        lastFrameMinY = box.minY;
        lastFrameMaxX = box.maxX;
        lastFrameMaxY = box.maxY;
        return true;
      }
      _removeRamFrame(ram);
    }

    final tmpU32 = _ensureU32Scratch(expectedPx);
    final ok = tryReadFrameU32(
      entryKey: entryKey,
      width: width,
      height: height,
      totalFrames: totalFrames,
      poster: poster,
      frameIndex: frameIndex,
      dstPixels: tmpU32,
    );
    if (ok) {
      _unpackU32ToU8(tmpU32, expectedPx, dstBgra);
    }
    return ok;
  }

  /// Encodes `srcPixels[srcBaseOffset .. srcBaseOffset + width * height)` into
  /// L1 Cropped FLR32 RAM (skipping LZ4 & CRC31 when disk cache is inactive)
  /// and appends full-frame LZ4 + CRC31 to `<entryKey>.flcache` when enabled.
  ({int compressedBytes, int entryDiskBytes, int crc31, int fpHi, int fpLo})
  storeFrameU32({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint32List srcPixels,
    int srcBaseOffset = 0,
    required Lz4Scratch scratch,
    ({bool isEmpty, int minX, int minY, int maxX, int maxY})? bbox,
  }) {
    final expectedPx = width * height;
    if (frameIndex < 0 ||
        frameIndex >= totalFrames ||
        srcBaseOffset < 0 ||
        srcBaseOffset + expectedPx > srcPixels.length) {
      return (
        compressedBytes: 0,
        entryDiskBytes: 0,
        crc31: 0,
        fpHi: 0,
        fpLo: 0,
      );
    }
    final resolvedBbox =
        bbox ?? findNonZeroBboxU32(srcPixels, width, height, srcBaseOffset);
    final ramEncoded = _encodeCroppedRamPayload(
      srcPixels: srcPixels,
      srcBaseOffset: srcBaseOffset,
      width: width,
      height: height,
      bbox: resolvedBbox,
    );
    lastFrameFpHi = ramEncoded.fpHi;
    lastFrameFpLo = ramEncoded.fpLo;
    lastFrameHasBbox = true;
    lastFrameIsEmpty = resolvedBbox.isEmpty;
    lastFrameMinX = resolvedBbox.minX;
    lastFrameMinY = resolvedBbox.minY;
    lastFrameMaxX = resolvedBbox.maxX;
    lastFrameMaxY = resolvedBbox.maxY;

    if (maximumRamBytes > 0) {
      _putRamBox(
        entryKey: entryKey,
        frameIndex: frameIndex,
        totalFrames: totalFrames,
        codec: ramEncoded.codec,
        words: ramEncoded.words,
        bytes: ramEncoded.bytes,
        minX: ramEncoded.minX,
        minY: ramEncoded.minY,
        maxX: ramEncoded.maxX,
        maxY: ramEncoded.maxY,
        fpHi: ramEncoded.fpHi,
        fpLo: ramEncoded.fpLo,
      );
    }

    var diskSize = 0;
    var diskCrc = 0;
    final dir = _diskDir;
    if (dir != null && isDiskCacheSupported && expectedPx > 0) {
      final expectedBytes = expectedPx << 2;
      final Uint8List srcBgra;
      if (!_isWasm) {
        srcBgra = Uint8List.sublistView(
          srcPixels,
          srcBaseOffset,
          srcBaseOffset + expectedPx,
        );
      } else {
        srcBgra = _ensureU8DiskScratch(expectedBytes);
        _unpackU32ToU8(srcPixels, expectedPx, srcBgra);
      }
      final written = _writeDiskFrameLz4(
        entryKey: entryKey,
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: poster,
        frameIndex: frameIndex,
        srcBgra: srcBgra,
        expectedBytes: expectedBytes,
        scratch: scratch,
      );
      diskSize = written.entryDiskBytes;
      diskCrc = written.crc31;
    }

    return (
      compressedBytes: ramEncoded.codec == _RamCodec.flq
          ? ramEncoded.bytes.length
          : (ramEncoded.words.length << 2),
      entryDiskBytes: diskSize,
      crc31: diskCrc,
      fpHi: ramEncoded.fpHi,
      fpLo: ramEncoded.fpLo,
    );
  }

  ({int entryDiskBytes, int crc31}) _writeDiskFrameLz4({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint8List srcBgra,
    required int expectedBytes,
    required Lz4Scratch scratch,
  }) {
    final maxOut = Lz4Codec.maxCompressedLength(expectedBytes);
    final dst = scratch.ensureOutputCapacity(maxOut);
    final native = useNativeEncoder && expectedBytes > 0
        ? encodeCacheFrameNative(
            srcBgra,
            expectedBytes,
            dst,
            scratch.hashTable,
            _crcTable,
          )
        : null;
    final int written;
    if (native != null) {
      written = native.length;
    } else if (_isWasm) {
      written = Lz4Codec.compressIntoWasmMonoDst(
        srcBgra,
        expectedBytes,
        dst,
        scratch.hashTable,
        abortAtLength: expectedBytes,
      );
    } else {
      written = Lz4Codec.compressInto(
        srcBgra,
        expectedBytes,
        dst,
        scratch.hashTable,
        abortAtLength: expectedBytes,
      );
    }
    final bool isRaw;
    final Uint8List srcPayload;
    final int payloadLen;
    if (written < 0 || written >= expectedBytes) {
      isRaw = true;
      srcPayload = srcBgra;
      payloadLen = expectedBytes;
    } else {
      isRaw = false;
      srcPayload = dst;
      payloadLen = written;
    }
    final check = native?.crc ?? crc31(srcPayload, 0, payloadLen);
    scratch.recordOutputUse(maxOut);

    var diskSize = 0;
    final file = _openOrCreateFile(
      entryKey: entryKey,
      width: width,
      height: height,
      frameCount: totalFrames,
      poster: poster,
      createIfMissing: true,
      minimumPayloadBytes: payloadLen,
    );
    if (file != null) {
      diskSize = _appendFrameToDisk(
        file,
        frameIndex,
        srcPayload,
        payloadLen,
        isRaw,
        check,
      );
    }
    return (entryDiskBytes: diskSize, crc31: check);
  }

  /// Stores `srcBgra[0 .. width * height * 4)` into L1 Cropped FLR32 RAM LRU
  /// and (when enabled) append-only `<entryKey>.flcache` via LZ4 + CRC31.
  ({int compressedBytes, int entryDiskBytes, int crc31, int fpHi, int fpLo})
  storeFrame({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int frameIndex,
    required Uint8List srcBgra,
    required Lz4Scratch scratch,
    ({bool isEmpty, int minX, int minY, int maxX, int maxY})? bbox,
  }) {
    final expectedPx = width * height;
    final expectedBytes = expectedPx << 2;
    if (frameIndex < 0 ||
        frameIndex >= totalFrames ||
        srcBgra.length < expectedBytes) {
      return (
        compressedBytes: 0,
        entryDiskBytes: 0,
        crc31: 0,
        fpHi: 0,
        fpLo: 0,
      );
    }
    if (!_isWasm && (srcBgra.offsetInBytes & 3) == 0) {
      final srcU32 = srcBgra.buffer.asUint32List(
        srcBgra.offsetInBytes,
        expectedPx,
      );
      return storeFrameU32(
        entryKey: entryKey,
        width: width,
        height: height,
        totalFrames: totalFrames,
        poster: poster,
        frameIndex: frameIndex,
        srcPixels: srcU32,
        scratch: scratch,
        bbox: bbox,
      );
    }
    final tmpU32 = _ensureU32Scratch(expectedPx);
    _packU8ToU32(srcBgra, expectedPx, tmpU32);
    return storeFrameU32(
      entryKey: entryKey,
      width: width,
      height: height,
      totalFrames: totalFrames,
      poster: poster,
      frameIndex: frameIndex,
      srcPixels: tmpU32,
      scratch: scratch,
      bbox: bbox,
    );
  }

  bool deleteDiskEntry(String entryKey) {
    final open = _openFiles.remove(entryKey);
    if (open != null) {
      try {
        open.handle.close();
      } catch (_) {}
    }
    final dir = _diskDir;
    if (dir == null || !isDiskCacheSupported) return false;
    return PlatformDiskFs.deleteFile(joinPath(dir, '$entryKey.flcache'));
  }

  /// Aliases [toFrameIndex] to reuse [fromFrameIndex]'s compressed RAM payload
  /// and on-disk `.flcache` payload without duplicating compressed bytes.
  ({int entryDiskBytes, int fpHi, int fpLo, bool aliased}) aliasFrame({
    required String entryKey,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int fromFrameIndex,
    required int toFrameIndex,
  }) {
    final expectedPx = width * height;
    final expectedBytes = expectedPx << 2;
    if (fromFrameIndex < 0 ||
        toFrameIndex < 0 ||
        fromFrameIndex >= totalFrames ||
        toFrameIndex >= totalFrames) {
      return (entryDiskBytes: 0, fpHi: 0, fpLo: 0, aliased: false);
    }
    var fpHi = 0;
    var fpLo = 0;
    var ok = false;

    final srcEntry = _ramEntries[entryKey];
    final srcRam = srcEntry?.getFrame(fromFrameIndex);
    if (srcRam != null) {
      _lruTouch(srcRam);
      if (computeFingerprints) {
        if (srcRam.fpHi == 0 && srcRam.fpLo == 0) {
          final box = srcRam.box;
          if (box.isEmpty) {
            final (h, l) = Rle32Codec.fingerprintCropped(
              null,
              0,
              0,
              width,
              height,
              0,
              0,
              0,
              0,
            );
            srcRam.fpHi = h;
            srcRam.fpLo = l;
          } else {
            final tmp = _ensureU32Scratch(expectedPx);
            final preZero = box.cropW < width || box.cropH < height;
            if (preZero) {
              Rle32Codec.zeroFillU32(tmp, 0, expectedPx);
            }
            if (_decodeRamBoxStrided(
              box,
              tmp,
              0,
              width,
              box.minX,
              box.minY,
              skipZeroRuns: preZero,
            )) {
              final (h, l) =
                  fingerprintCroppedU32Native(
                    tmp,
                    0,
                    width,
                    width,
                    height,
                    box.minX,
                    box.minY,
                    box.cropW,
                    box.cropH,
                  ) ??
                  Rle32Codec.fingerprintCropped(
                    tmp,
                    0,
                    width,
                    width,
                    height,
                    box.minX,
                    box.minY,
                    box.cropW,
                    box.cropH,
                  );
              srcRam.fpHi = h;
              srcRam.fpLo = l;
            }
          }
        }
        fpHi = srcRam.fpHi;
        fpLo = srcRam.fpLo;
      }
      _putAliasRam(
        entryKey: entryKey,
        frameIndex: toFrameIndex,
        totalFrames: totalFrames,
        source: srcRam,
      );
      lastFrameHasBbox = true;
      lastFrameIsEmpty = srcRam.box.isEmpty;
      lastFrameMinX = srcRam.box.minX;
      lastFrameMinY = srcRam.box.minY;
      lastFrameMaxX = srcRam.box.maxX;
      lastFrameMaxY = srcRam.box.maxY;
      ok = true;
    }

    var diskSize = 0;
    final dir = _diskDir;
    if (dir != null && isDiskCacheSupported && expectedBytes > 0) {
      final file = _openOrCreateFile(
        entryKey: entryKey,
        width: width,
        height: height,
        frameCount: totalFrames,
        poster: poster,
        createIfMissing: false,
      );
      if (file != null && file.offsets[fromFrameIndex] != 0) {
        if (computeFingerprints && !ok) {
          final tmpU32 = _ensureU32Scratch(expectedPx);
          final tmpBytes = !_isWasm
              ? Uint8List.sublistView(tmpU32, 0, expectedPx)
              : _ensureU8DiskScratch(expectedBytes);
          if (_readDiskSlotIntoBytes(
            entryKey: entryKey,
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: poster,
            frameIndex: fromFrameIndex,
            dstBgra: tmpBytes,
            expectedBytes: expectedBytes,
          )) {
            if (_isWasm) _packU8ToU32(tmpBytes, expectedPx, tmpU32);
            final b = findNonZeroBboxU32(tmpU32, width, height);
            (fpHi, fpLo) = b.isEmpty
                ? Rle32Codec.fingerprintCropped(
                    null,
                    0,
                    0,
                    width,
                    height,
                    0,
                    0,
                    0,
                    0,
                  )
                : (fingerprintCroppedU32Native(
                        tmpU32,
                        0,
                        width,
                        width,
                        height,
                        b.minX,
                        b.minY,
                        b.maxX - b.minX + 1,
                        b.maxY - b.minY + 1,
                      ) ??
                      Rle32Codec.fingerprintCropped(
                        tmpU32,
                        0,
                        width,
                        width,
                        height,
                        b.minX,
                        b.minY,
                        b.maxX - b.minX + 1,
                        b.maxY - b.minY + 1,
                      ));
          }
        }
        diskSize = _aliasDiskSlot(file, fromFrameIndex, toFrameIndex);
        ok = true;
      }
    }
    if (ok) {
      lastFrameFpHi = fpHi;
      lastFrameFpLo = fpLo;
    }
    return (entryDiskBytes: diskSize, fpHi: fpHi, fpLo: fpLo, aliased: ok);
  }

  void evictEntryRam(String entryKey) {
    _oversizedEntries.remove(entryKey);
    final entry = _ramEntries.remove(entryKey);
    if (entry == null) return;
    for (final frame
        in (entry.dense != null
            ? entry.dense!.whereType<_RamFrame>()
            : entry.sparse!.values)) {
      _lruUnlink(frame);
      if (--frame.box.refs == 0) {
        _ramBytes -= frame.box.byteLength;
      }
    }
  }

  void closeOpenFiles() {
    for (final open in _openFiles.values) {
      _flushOpenFileBatch(open);
      try {
        open.handle.close();
      } catch (_) {}
    }
    _openFiles.clear();
  }

  void clearRam() {
    _ramEntries.clear();
    _oversizedEntries.clear();
    _lruHead = null;
    _lruTail = null;
    _ramBytes = 0;
    shrinkScratch();
  }

  void dispose() {
    closeOpenFiles();
    clearRam();
  }

  bool _decodePayload(
    Uint8List src,
    int offset,
    int length,
    bool isRaw,
    Uint8List dstBgra,
    int expectedBytes, {
    int? expectedCrc,
  }) {
    if (useNativeDecoder) {
      final decoded = decodeCacheFrameNative(
        src,
        offset,
        length,
        dstBgra,
        expectedBytes,
        isRaw,
        expectedCrc,
        _crcTable,
      );
      if (decoded != null) {
        readStats?.nativeDecodes++;
        return decoded;
      }
    }
    readStats?.dartDecodes++;
    if (expectedCrc != null && crc31(src, offset, length) != expectedCrc) {
      return false;
    }
    if (isRaw) {
      if (length != expectedBytes) return false;
      dstBgra.setRange(0, expectedBytes, src, offset);
      return true;
    }
    try {
      final decoded = (_isWasm && offset == 0)
          ? Lz4Codec.decompressIntoWasmMono(src, length, dstBgra, expectedBytes)
          : Lz4Codec.decompressInto(
              src,
              offset,
              length,
              dstBgra,
              expectedBytes,
            );
      assert(decoded == expectedBytes);
      return true;
    } on FormatException {
      return false;
    }
  }

  void _lruLinkTail(_RamFrame frame) {
    frame.lruPrev = _lruTail;
    frame.lruNext = null;
    final tail = _lruTail;
    if (tail != null) {
      tail.lruNext = frame;
    } else {
      _lruHead = frame;
    }
    _lruTail = frame;
  }

  void _lruUnlink(_RamFrame frame) {
    final prev = frame.lruPrev;
    final next = frame.lruNext;
    if (prev != null) {
      prev.lruNext = next;
    } else {
      _lruHead = next;
    }
    if (next != null) {
      next.lruPrev = prev;
    } else {
      _lruTail = prev;
    }
    frame.lruPrev = null;
    frame.lruNext = null;
  }

  void _lruTouch(_RamFrame frame) {
    final now = ++_ramClock;
    frame.lastUsed = now;
    final entry = _ramEntries[frame.entryKey];
    if (entry != null) {
      entry.lastHitClock = now;
      entry.lastActivityClock = now;
      entry.hitCount++;
    }
    if (identical(_lruTail, frame)) return;
    _lruUnlink(frame);
    _lruLinkTail(frame);
  }

  void _putAliasRam({
    required String entryKey,
    required int frameIndex,
    required int totalFrames,
    required _RamFrame source,
  }) {
    final box = source.box;
    if (maximumRamBytes <= 0 || box.byteLength > maximumRamBytes) return;
    var entry = _ramEntries[entryKey];
    if (entry == null) {
      entry = _ramEntries[entryKey] = _RamEntry(entryKey, totalFrames);
    } else if (totalFrames > 0) {
      entry.totalFrames = totalFrames;
    }
    final existing = entry.getFrame(frameIndex);
    if (existing != null) {
      if (identical(existing.box, box)) {
        _lruTouch(existing);
        return;
      }
      _removeRamFrame(existing);
      entry = _ramEntries[entryKey] ??= _RamEntry(entryKey, totalFrames);
    }
    box.refs++;
    final frame = _RamFrame(
      entryKey: entryKey,
      frameIndex: frameIndex,
      box: box,
      fpHi: source.fpHi,
      fpLo: source.fpLo,
      lastUsed: ++_ramClock,
    );
    entry.setFrame(frameIndex, frame);
    entry.cachedCount++;
    entry.lastActivityClock = frame.lastUsed;
    _lruLinkTail(frame);
    _updateOversizedFlag(entry);
  }

  void _putRamBox({
    required String entryKey,
    required int frameIndex,
    int totalFrames = 0,
    required _RamCodec codec,
    required Uint32List words,
    required Uint8List bytes,
    required int minX,
    required int minY,
    required int maxX,
    required int maxY,
    required int fpHi,
    required int fpLo,
  }) {
    final byteLen = codec == _RamCodec.flq ? bytes.length : (words.length << 2);
    if (maximumRamBytes <= 0 || byteLen > maximumRamBytes) return;
    var entry = _ramEntries[entryKey];
    if (entry != null) {
      if (totalFrames > 0) entry.totalFrames = totalFrames;
      final existing = entry.getFrame(frameIndex);
      if (existing != null) {
        _removeRamFrame(existing);
        entry = _ramEntries[entryKey];
      }
    }
    final prevCount = entry?.cachedCount ?? 0;
    final prevBytes = entry?.ramBytes ?? 0;
    final knownTotal = entry?.totalFrames ?? totalFrames;
    final isOversized = _wouldExceedRam(
      knownTotal,
      prevCount + 1,
      prevBytes + byteLen,
    );
    final now = ++_ramClock;
    final incomingEst = knownTotal > 0
        ? ((prevBytes + byteLen) * knownTotal) ~/ (prevCount + 1)
        : (prevBytes + byteLen);
    if (isOversized) {
      _oversizedEntries.add(entryKey);
      // Evict only oversized entries' frames; never cannibalize smaller loops
      // that can fit completely in RAM just to buffer an un-cacheable stream.
      _evictOversizedFor(byteLen);
      if (ramBytes + byteLen > maximumRamBytes) return;
    } else {
      _oversizedEntries.remove(entryKey);
      final admitted = _makeRamRoom(
        byteLen,
        protectedEntry: entryKey,
        incomingEstBytes: incomingEst,
      );
      if (!admitted) return;
    }
    entry = _ramEntries[entryKey] ??= _RamEntry(entryKey, totalFrames);
    if (totalFrames > 0) entry.totalFrames = totalFrames;
    final box = _RamPayloadBox(
      codec: codec,
      words: words,
      bytes: bytes,
      minX: minX,
      minY: minY,
      maxX: maxX,
      maxY: maxY,
    )..refs = 1;
    final frame = _RamFrame(
      entryKey: entryKey,
      frameIndex: frameIndex,
      box: box,
      fpHi: fpHi,
      fpLo: fpLo,
      lastUsed: now,
    );
    entry.lastActivityClock = now;
    entry.setFrame(frameIndex, frame);
    entry.cachedCount++;
    entry.ramBytes += byteLen;
    _ramBytes += byteLen;
    _lruLinkTail(frame);
    _updateOversizedFlag(entry);
  }

  bool _wouldExceedRam(int total, int cachedCount, int entryBytes) {
    if (total > 0 && cachedCount >= 1 && cachedCount < total) {
      final estimatedLoopBytes = (entryBytes * total) ~/ cachedCount;
      // On frame 1 require a 1.25x margin (frame 0 can be denser/lighter);
      // from frame 2 onward use the direct loop estimate.
      final threshold = cachedCount == 1
          ? (maximumRamBytes * 5) ~/ 4
          : maximumRamBytes;
      return estimatedLoopBytes > threshold;
    }
    return false;
  }

  void _updateOversizedFlag(_RamEntry entry) {
    if (_wouldExceedRam(entry.totalFrames, entry.cachedCount, entry.ramBytes)) {
      entry.oversized = true;
      _oversizedEntries.add(entry.entryKey);
    } else {
      entry.oversized = false;
      _oversizedEntries.remove(entry.entryKey);
    }
  }

  void _evictOversizedFor(int added) {
    while (ramBytes + added > maximumRamBytes && _oversizedEntries.isNotEmpty) {
      _RamEntry? victimEntry;
      for (final candidate in _oversizedEntries) {
        final e = _ramEntries[candidate];
        if (e != null && e.cachedCount > 0) {
          victimEntry = e;
          break;
        }
      }
      if (victimEntry == null) {
        _oversizedEntries.clear();
        break;
      }
      final victimFrame = victimEntry.takeFirstFrame();
      if (victimFrame == null) {
        _oversizedEntries.remove(victimEntry.entryKey);
        continue;
      }
      _removeRamFrame(victimFrame);
    }
  }

  bool _makeRamRoom(
    int added, {
    String? protectedEntry,
    int incomingEstBytes = 0,
  }) {
    while (ramBytes + added > maximumRamBytes) {
      // Tier 1: Evict frames from un-cacheable giant loops before cannibalizing
      // smaller loops that can warm completely and release their compiled scenes.
      var evictedOversized = false;
      if (_oversizedEntries.isNotEmpty) {
        _RamEntry? victimEntry;
        for (final candidate in _oversizedEntries) {
          final e = _ramEntries[candidate];
          if (e == null || e.cachedCount == 0) continue;
          if (candidate != protectedEntry) {
            victimEntry = e;
            break;
          }
          victimEntry ??= e;
        }
        if (victimEntry != null) {
          final victimFrame = victimEntry.takeFirstFrame();
          if (victimFrame != null) {
            _removeRamFrame(victimFrame);
            evictedOversized = true;
          } else {
            _oversizedEntries.remove(victimEntry.entryKey);
          }
        }
      }
      if (evictedOversized) continue;

      final activeWindow = math.max(16, _ramEntries.length * 12);

      // Tier 2: Evict any stale (cold / scrolled-off / GPU-resident) entry
      // first, or break concurrent multi-loop warmup deadlocks by sacrificing
      // the largest incomplete loop instead of nibbling every loop via LRU.
      _RamEntry? coldVictim;
      _RamEntry? largestActiveIncomplete;
      for (final e in _ramEntries.values) {
        if (e.cachedCount <= 0 || e.entryKey == protectedEntry) continue;
        final isStale = (_ramClock - e.lastActivityClock) > activeWindow;
        if (isStale) {
          if (coldVictim == null ||
              e.lastActivityClock < coldVictim.lastActivityClock) {
            coldVictim = e;
          }
          continue;
        }
        if (!e.isComplete) {
          if (largestActiveIncomplete == null ||
              e.estimatedLoopBytes >
                  largestActiveIncomplete.estimatedLoopBytes ||
              (e.estimatedLoopBytes ==
                      largestActiveIncomplete.estimatedLoopBytes &&
                  e.entryKey.compareTo(largestActiveIncomplete.entryKey) > 0)) {
            largestActiveIncomplete = e;
          }
        }
      }

      if (coldVictim != null) {
        final victimFrame = coldVictim.takeFirstFrame();
        if (victimFrame != null) {
          _removeRamFrame(victimFrame);
          continue;
        }
      }

      if (largestActiveIncomplete != null) {
        final incomingIsLarger =
            protectedEntry != null &&
            incomingEstBytes > 0 &&
            (incomingEstBytes > largestActiveIncomplete.estimatedLoopBytes ||
                (incomingEstBytes ==
                        largestActiveIncomplete.estimatedLoopBytes &&
                    protectedEntry.compareTo(largestActiveIncomplete.entryKey) >
                        0));
        if (incomingIsLarger) {
          // Yield to smaller concurrent loops warming on this shard instead of
          // ping-ponging frames with them.
          return false;
        }
        final victimFrame = largestActiveIncomplete.takeFirstFrame();
        if (victimFrame != null) {
          _removeRamFrame(victimFrame);
          continue;
        }
      }

      // Tier 3: Protect concurrently-active complete loops (actively receiving
      // worker RAM hits) from being cannibalized by an equal-or-larger
      // streaming loop, preventing Belady LRU thrashing.
      _RamEntry? largestHotComplete;
      var hasAnyOtherEntry = false;
      var allOthersHotComplete = true;
      for (final e in _ramEntries.values) {
        if (e.cachedCount <= 0 || e.entryKey == protectedEntry) continue;
        hasAnyOtherEntry = true;
        final hotComplete =
            e.isComplete && (_ramClock - e.lastActivityClock) <= activeWindow;
        if (hotComplete) {
          if (largestHotComplete == null ||
              e.ramBytes > largestHotComplete.ramBytes) {
            largestHotComplete = e;
          }
        } else {
          allOthersHotComplete = false;
        }
      }

      if (protectedEntry != null &&
          hasAnyOtherEntry &&
          allOthersHotComplete &&
          largestHotComplete != null) {
        // Admit only if the incoming loop is meaningfully smaller than the
        // largest hot complete loop (packing strictly more complete loops in
        // RAM); otherwise reject admission so active complete loops stay 100%
        // hit-rate intact.
        if (incomingEstBytes > 0 &&
            incomingEstBytes * 10 < largestHotComplete.ramBytes * 9) {
          final victimFrame = largestHotComplete.takeFirstFrame();
          if (victimFrame != null) {
            _removeRamFrame(victimFrame);
            continue;
          }
        }
        return false;
      }

      final oldest = _lruHead;
      if (oldest == null) break;
      _removeRamFrame(oldest);
    }
    return ramBytes + added <= maximumRamBytes;
  }

  void _removeRamFrame(_RamFrame frame) {
    _lruUnlink(frame);
    final entry = _ramEntries[frame.entryKey];
    if (entry != null) {
      entry.clearSlot(frame.frameIndex);
      entry.cachedCount--;
    }
    if (--frame.box.refs == 0) {
      final bytesLen = frame.box.byteLength;
      _ramBytes -= bytesLen;
      if (entry != null) {
        entry.ramBytes = entry.ramBytes > bytesLen
            ? entry.ramBytes - bytesLen
            : 0;
      }
    }
    if (entry != null) {
      if (entry.cachedCount <= 0) {
        _ramEntries.remove(frame.entryKey);
        _oversizedEntries.remove(frame.entryKey);
      } else {
        _updateOversizedFlag(entry);
      }
    }
  }

  _OpenFlCacheFile? _openOrCreateFile({
    required String entryKey,
    required int width,
    required int height,
    required int frameCount,
    required bool poster,
    required bool createIfMissing,
    int minimumPayloadBytes = 1,
  }) {
    // Leave room for the frame payload. Check before multiplying or
    // opening a file, since frameCount comes from the authored composition.
    if (maximumDiskBytes <= headerSize + minimumPayloadBytes) return null;
    final maxIndexBytes = math.min(
      _maximumIndexBytes,
      maximumDiskBytes - headerSize - minimumPayloadBytes,
    );
    if (frameCount <= 0 || frameCount > maxIndexBytes ~/ slotSize) return null;
    final existing = _lookupOpenFile(
      entryKey,
      width,
      height,
      frameCount,
      poster,
    );
    if (existing != null) return existing;

    final dir = _diskDir;
    if (dir == null) return null;
    final path = joinPath(dir, '$entryKey.flcache');
    if (!createIfMissing && !PlatformDiskFs.exists(path)) return null;

    final maxOpen = math.max(1, maximumOpenFiles);
    while (_openFiles.length >= maxOpen) {
      final oldestKey = _openFiles.keys.first;
      final victim = _openFiles.remove(oldestKey);
      readStats?.fileEvictions++;
      if (victim != null) _flushOpenFileBatch(victim);
      try {
        victim?.handle.close();
      } catch (_) {}
    }

    final handle = PlatformDiskFs.openReadWrite(path);
    if (handle == null) return null;
    readStats?.fileOpens++;

    final expectedBytes = width * height * 4;
    final payloadStart = headerSize + frameCount * slotSize;

    try {
      final len = handle.length;
      if (len >= 8 && handle.readExactAt(0, _headerScratch, 8)) {
        final bd = ByteData.sublistView(_headerScratch);
        final fileMagic = bd.getUint32(0, Endian.little);
        final fileVersion = bd.getUint32(4, Endian.little);

        if (fileMagic == magic && fileVersion != version) {
          // Storage format upgrade (e.g. FLC1 v2 -> v3): cleanly invalidate
          // without counting as disk corruption.
          if (!createIfMissing) {
            handle.close();
            PlatformDiskFs.deleteFile(path);
            return null;
          }
        } else if (fileMagic == magic &&
            fileVersion == version &&
            len >= headerSize &&
            handle.readExactAt(0, _headerScratch, headerSize)) {
          final fw = bd.getInt32(8, Endian.little);
          final fh = bd.getInt32(12, Endian.little);
          final fCount = bd.getInt32(16, Endian.little);
          final flags = bd.getUint32(20, Endian.little);
          final fUncomp = bd.getUint32(28, Endian.little);
          final fRasterVersion = bd.getUint32(32, Endian.little);

          if (fRasterVersion != rasterVersion) {
            // Raster semantics upgrade: cleanly invalidate stale pixels
            // without counting as disk corruption.
            if (!createIfMissing) {
              handle.close();
              PlatformDiskFs.deleteFile(path);
              return null;
            }
          } else if (len >= payloadStart &&
              fw == width &&
              fh == height &&
              fCount == frameCount &&
              fUncomp == expectedBytes) {
            final indexBytesLen = frameCount * slotSize;
            final idxBuf = _ensureIoScratch(indexBytesLen);
            if (handle.readExactAt(headerSize, idxBuf, indexBytesLen)) {
              final ibd = ByteData.sublistView(idxBuf, 0, indexBytesLen);
              final offsets = Uint64List(frameCount);
              final lengths = Uint32List(frameCount);
              final metas = Uint32List(frameCount);
              var validCount = 0;
              var corruptIndex = false;
              var maxEnd = payloadStart;
              for (var i = 0; i < frameCount; i++) {
                final s = i * slotSize;
                final off = ibd.getUint64(s, Endian.little);
                final l = ibd.getUint32(s + 8, Endian.little);
                final m = ibd.getUint32(s + 12, Endian.little);
                if (off == 0) continue;
                if (off >= payloadStart &&
                    l > 0 &&
                    l <= expectedBytes &&
                    off <= len - l) {
                  offsets[i] = off;
                  lengths[i] = l;
                  metas[i] = m;
                  validCount++;
                  maxEnd = math.max(maxEnd, off + l);
                } else {
                  corruptIndex = true;
                  break;
                }
              }
              if (!corruptIndex) {
                if (maxEnd < len) {
                  // Trim dangling incomplete frame tail left by an interrupted write.
                  recoveredCorruptions++;
                  handle.truncate(maxEnd);
                }
                final completed =
                    (flags & flagCompleted) != 0 && validCount == frameCount;
                final opened = _OpenFlCacheFile(
                  entryKey: entryKey,
                  path: path,
                  handle: handle,
                  width: width,
                  height: height,
                  frameCount: frameCount,
                  uncompressedFrameBytes: expectedBytes,
                  poster: poster,
                  completed: completed,
                  writtenCount: validCount,
                  fileBytes: maxEnd,
                  offsets: offsets,
                  lengths: lengths,
                  metas: metas,
                );
                _openFiles[entryKey] = opened;
                return opened;
              }
            }
            recoveredCorruptions++;
            if (!createIfMissing) {
              handle.close();
              PlatformDiskFs.deleteFile(path);
              return null;
            }
          } else {
            // Header mismatch or truncated payload.
            recoveredCorruptions++;
            if (!createIfMissing) {
              handle.close();
              PlatformDiskFs.deleteFile(path);
              return null;
            }
          }
        } else {
          // Corrupt magic or truncated header.
          recoveredCorruptions++;
          if (!createIfMissing) {
            handle.close();
            PlatformDiskFs.deleteFile(path);
            return null;
          }
        }
      } else if (len > 0 || !createIfMissing) {
        recoveredCorruptions++;
        if (!createIfMissing) {
          handle.close();
          PlatformDiskFs.deleteFile(path);
          return null;
        }
      }

      // Initialize clean `.flcache` header + empty index table.
      handle.truncate(0);
      _headerScratch.fillRange(0, headerSize, 0);
      final hbd = ByteData.sublistView(_headerScratch);
      hbd.setUint32(0, magic, Endian.little);
      hbd.setUint32(4, version, Endian.little);
      hbd.setInt32(8, width, Endian.little);
      hbd.setInt32(12, height, Endian.little);
      hbd.setInt32(16, frameCount, Endian.little);
      hbd.setUint32(20, poster ? flagPoster : 0, Endian.little);
      hbd.setUint32(24, 0, Endian.little);
      hbd.setUint32(28, expectedBytes, Endian.little);
      hbd.setUint32(32, rasterVersion, Endian.little);
      handle.writeAt(0, _headerScratch, 0, headerSize);

      final indexBytesLen = frameCount * slotSize;
      final zeroIdx = _ensureIoScratch(indexBytesLen);
      zeroIdx.fillRange(0, indexBytesLen, 0);
      handle.writeAt(headerSize, zeroIdx, 0, indexBytesLen);

      final created = _OpenFlCacheFile(
        entryKey: entryKey,
        path: path,
        handle: handle,
        width: width,
        height: height,
        frameCount: frameCount,
        uncompressedFrameBytes: expectedBytes,
        poster: poster,
        completed: false,
        writtenCount: 0,
        fileBytes: payloadStart,
        offsets: Uint64List(frameCount),
        lengths: Uint32List(frameCount),
        metas: Uint32List(frameCount),
      );
      _openFiles[entryKey] = created;
      return created;
    } catch (_) {
      recoveredCorruptions++;
      try {
        handle.close();
      } catch (_) {}
      PlatformDiskFs.deleteFile(path);
      return null;
    }
  }

  bool _syncIndexFromDisk(_OpenFlCacheFile file, int diskLen) {
    if (diskLen < file.payloadStart) return false;
    final indexBytesLen = file.frameCount * slotSize;
    final idxBuf = _ensureIoScratch(indexBytesLen);
    if (!file.handle.readExactAt(headerSize, idxBuf, indexBytesLen)) {
      return false;
    }
    final ibd = ByteData.sublistView(idxBuf, 0, indexBytesLen);
    var validCount = 0;
    for (var i = 0; i < file.frameCount; i++) {
      final s = i * slotSize;
      final off = ibd.getUint64(s, Endian.little);
      final l = ibd.getUint32(s + 8, Endian.little);
      final m = ibd.getUint32(s + 12, Endian.little);
      if (off >= file.payloadStart &&
          l > 0 &&
          l <= file.uncompressedFrameBytes &&
          off <= diskLen - l) {
        file.offsets[i] = off;
        file.lengths[i] = l;
        file.metas[i] = m;
        validCount++;
      } else {
        file.offsets[i] = 0;
        file.lengths[i] = 0;
        file.metas[i] = 0;
      }
    }
    file.writtenCount = validCount;
    file.completed = validCount >= file.frameCount;
    file.fileBytes = diskLen;
    return true;
  }

  void _markSlotDirty(_OpenFlCacheFile file, int frameIndex) {
    if (file.dirtySlotMin < 0 || frameIndex < file.dirtySlotMin) {
      file.dirtySlotMin = frameIndex;
    }
    if (frameIndex > file.dirtySlotMax) {
      file.dirtySlotMax = frameIndex;
    }
    file.dirtyHeader = true;
  }

  void _flushOpenFileBatch(_OpenFlCacheFile file) {
    if (file.dirtySlotMin < 0 && !file.dirtyHeader) {
      file.syncedInBatch = false;
      return;
    }
    try {
      if (file.dirtySlotMin >= 0) {
        final minIdx = file.dirtySlotMin;
        final maxIdx = file.dirtySlotMax;
        final count = maxIdx - minIdx + 1;
        if (count == 1) {
          final sbd = ByteData.sublistView(_slotScratch);
          sbd.setUint64(0, file.offsets[minIdx], Endian.little);
          sbd.setUint32(8, file.lengths[minIdx], Endian.little);
          sbd.setUint32(12, file.metas[minIdx], Endian.little);
          file.handle.writeAt(
            headerSize + minIdx * slotSize,
            _slotScratch,
            0,
            slotSize,
          );
        } else {
          final byteLen = count * slotSize;
          final buf = _ensureIoScratch(byteLen);
          final bd = ByteData.sublistView(buf, 0, byteLen);
          for (var i = 0; i < count; i++) {
            final idx = minIdx + i;
            final off = i * slotSize;
            bd.setUint64(off, file.offsets[idx], Endian.little);
            bd.setUint32(off + 8, file.lengths[idx], Endian.little);
            bd.setUint32(off + 12, file.metas[idx], Endian.little);
          }
          file.handle.writeAt(headerSize + minIdx * slotSize, buf, 0, byteLen);
          _recordIoUse(byteLen);
        }
      }
      if (file.dirtyHeader) {
        final flags =
            (file.poster ? flagPoster : 0) |
            (file.completed ? flagCompleted : 0);
        final hbd = ByteData.sublistView(_headerScratch);
        hbd.setUint32(0, flags, Endian.little);
        hbd.setUint32(4, file.writtenCount, Endian.little);
        file.handle.writeAt(20, _headerScratch, 0, 8);
      }
    } catch (_) {
      recoveredCorruptions++;
    } finally {
      file.dirtySlotMin = -1;
      file.dirtySlotMax = -1;
      file.dirtyHeader = false;
      file.syncedInBatch = false;
    }
  }

  bool _ensureDiskSynced(_OpenFlCacheFile file) {
    if (_diskBatchDepth > 0 && file.syncedInBatch) return true;
    final diskLen = file.handle.length;
    if (diskLen != file.fileBytes) {
      if (diskLen < file.payloadStart || !_syncIndexFromDisk(file, diskLen)) {
        _openFiles.remove(file.entryKey);
        try {
          file.handle.close();
        } catch (_) {}
        return false;
      }
    }
    if (_diskBatchDepth > 0) file.syncedInBatch = true;
    return true;
  }

  int _aliasDiskSlot(_OpenFlCacheFile file, int fromIndex, int toIndex) {
    if (file.offsets[toIndex] != 0) return file.fileBytes;
    try {
      if (!_ensureDiskSynced(file)) return 0;
      if (file.offsets[toIndex] != 0) return file.fileBytes;
      final writeOffset = file.offsets[fromIndex];
      final writeLen = file.lengths[fromIndex];
      final writeMeta = file.metas[fromIndex];
      if (writeOffset == 0 || writeLen <= 0) return file.fileBytes;
      file.offsets[toIndex] = writeOffset;
      file.lengths[toIndex] = writeLen;
      file.metas[toIndex] = writeMeta;
      file.writtenCount++;
      final nowComplete = file.writtenCount >= file.frameCount;
      file.completed = nowComplete;
      if (_diskBatchDepth > 0) {
        _markSlotDirty(file, toIndex);
        return file.fileBytes;
      }
      final sbd = ByteData.sublistView(_slotScratch);
      sbd.setUint64(0, writeOffset, Endian.little);
      sbd.setUint32(8, writeLen, Endian.little);
      sbd.setUint32(12, writeMeta, Endian.little);
      file.handle.writeAt(
        headerSize + toIndex * slotSize,
        _slotScratch,
        0,
        slotSize,
      );
      final flags =
          (file.poster ? flagPoster : 0) | (nowComplete ? flagCompleted : 0);
      final hbd = ByteData.sublistView(_headerScratch);
      hbd.setUint32(0, flags, Endian.little);
      hbd.setUint32(4, file.writtenCount, Endian.little);
      file.handle.writeAt(20, _headerScratch, 0, 8);
      return file.fileBytes;
    } catch (_) {
      recoveredCorruptions++;
      return file.fileBytes;
    }
  }

  int _appendFrameToDisk(
    _OpenFlCacheFile file,
    int frameIndex,
    Uint8List payload,
    int payloadLen,
    bool isRaw,
    int check,
  ) {
    // Already recorded on disk? Return current file size without duplicating.
    if (file.offsets[frameIndex] != 0) {
      return file.fileBytes;
    }
    try {
      if (!_ensureDiskSynced(file)) return 0;
      if (file.offsets[frameIndex] != 0) {
        return file.fileBytes;
      }
      final writeOffset = math.max(file.payloadStart, file.fileBytes);
      file.handle.writeAt(writeOffset, payload, 0, payloadLen);

      final meta = (isRaw ? (1 << 31) : 0) | (check & 0x7FFFFFFF);
      file.offsets[frameIndex] = writeOffset;
      file.lengths[frameIndex] = payloadLen;
      file.metas[frameIndex] = meta;
      file.writtenCount++;
      file.fileBytes = writeOffset + payloadLen;

      final nowComplete = file.writtenCount >= file.frameCount;
      file.completed = nowComplete;
      if (_diskBatchDepth > 0) {
        _markSlotDirty(file, frameIndex);
        return file.fileBytes;
      }
      final sbd = ByteData.sublistView(_slotScratch);
      sbd.setUint64(0, writeOffset, Endian.little);
      sbd.setUint32(8, payloadLen, Endian.little);
      sbd.setUint32(12, meta, Endian.little);
      file.handle.writeAt(
        headerSize + frameIndex * slotSize,
        _slotScratch,
        0,
        slotSize,
      );
      final flags =
          (file.poster ? flagPoster : 0) | (nowComplete ? flagCompleted : 0);
      final hbd = ByteData.sublistView(_headerScratch);
      hbd.setUint32(0, flags, Endian.little);
      hbd.setUint32(4, file.writtenCount, Endian.little);
      file.handle.writeAt(20, _headerScratch, 0, 8);
      return file.fileBytes;
    } catch (_) {
      recoveredCorruptions++;
      return file.fileBytes;
    }
  }

  void _resetCorruptFile(_OpenFlCacheFile file) {
    recoveredCorruptions++;
    _openFiles.remove(file.entryKey);
    try {
      file.handle.close();
    } catch (_) {}
    PlatformDiskFs.deleteFile(file.path);
  }
}
