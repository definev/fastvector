import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:ffi/ffi.dart' as pkg_ffi;

const _asset = 'package:fastlottie_core/fastlottie_cache.dart';

@ffi.Native<ffi.Uint64 Function(ffi.Int64)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_create',
  isLeaf: true,
)
external int _cacheCreate(int maxRamBytes);

@ffi.Native<ffi.Void Function(ffi.Uint64)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_clear',
  isLeaf: true,
)
external void _cacheClear(int cacheId);

@ffi.Native<ffi.Void Function(ffi.Uint64)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_destroy',
  isLeaf: true,
)
external void _cacheDestroy(int cacheId);

@ffi.Native<ffi.Void Function(ffi.Uint64, ffi.Int64)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_set_budget',
  isLeaf: true,
)
external void _cacheSetBudget(int cacheId, int maxRamBytes);

@ffi.Native<ffi.Void Function(ffi.Uint64, ffi.Pointer<ffi.Uint8>)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_evict_entry',
  isLeaf: true,
)
external void _cacheEvictEntry(int cacheId, ffi.Pointer<ffi.Uint8> key);

@ffi.Native<ffi.Int64 Function(ffi.Uint64)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_ram_bytes',
  isLeaf: true,
)
external int _cacheRamBytes(int cacheId);

@ffi.Native<ffi.Int32 Function(ffi.Uint64, ffi.Pointer<ffi.Uint8>, ffi.Int32)>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_has_all_frames',
  isLeaf: true,
)
external int _cacheHasAllFrames(
  int cacheId,
  ffi.Pointer<ffi.Uint8> key,
  int totalFrames,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Uint64,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
  )
>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_store_from_u32',
  isLeaf: true,
)
external int _cacheStoreFromU32(
  int cacheId,
  ffi.Pointer<ffi.Uint8> key,
  int frameIdx,
  int totalFrames,
  ffi.Pointer<ffi.Uint32> srcBgra,
  int width,
  int height,
  int computeFp,
  ffi.Pointer<ffi.Uint32> outMeta6,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Uint64,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
  )
>(assetId: _asset, symbol: 'fastlottie_shared_cache_peek_meta', isLeaf: true)
external int _cachePeekMeta(
  int cacheId,
  ffi.Pointer<ffi.Uint8> key,
  int frameIdx,
  ffi.Pointer<ffi.Int32> outMeta7,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Uint64,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: _asset,
  symbol: 'fastlottie_shared_cache_decode_to_u32',
  isLeaf: true,
)
external int _cacheDecodeToU32(
  int cacheId,
  ffi.Pointer<ffi.Uint8> key,
  int frameIdx,
  ffi.Pointer<ffi.Uint32> dstU32,
  int dstBaseOffset,
  int dstStride,
  int offsetX,
  int offsetY,
  int skipZeroRuns,
);

// Non-leaf FFI bindings for ANativeWindow operations so Dart GC safepoints
// are never blocked if ANativeWindow_lock briefly waits on a GPU buffer.
@ffi.Native<ffi.Uint64 Function(ffi.Int64, ffi.Int32, ffi.Int32)>(
  assetId: _asset,
  symbol: 'fastlottie_surface_register',
)
external int _surfaceRegister(int nativeWindowPtr, int width, int height);

@ffi.Native<ffi.Void Function(ffi.Uint64)>(
  assetId: _asset,
  symbol: 'fastlottie_surface_close',
)
external void _surfaceClose(int handle);

@ffi.Native<
  ffi.Int32 Function(ffi.Uint64, ffi.Pointer<ffi.Uint32>, ffi.Int32, ffi.Int32)
>(assetId: _asset, symbol: 'fastlottie_surface_present_u32')
external int _surfacePresentU32(
  int handle,
  ffi.Pointer<ffi.Uint32> srcBgra,
  int width,
  int height,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Uint64,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Uint64,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
  )
>(assetId: _asset, symbol: 'fastlottie_shared_cache_present_surface')
external int _cachePresentSurface(
  int cacheId,
  ffi.Pointer<ffi.Uint8> key,
  int frameIdx,
  int surfaceHandle,
  int width,
  int height,
  ffi.Pointer<ffi.Uint32> scratchU32,
  int scratchCapPx,
);

@ffi.Native<ffi.Int32 Function()>(
  assetId: _asset,
  symbol: 'fastlottie_surface_host_is_attached',
  isLeaf: true,
)
external int _surfaceHostIsAttached();

@ffi.Native<ffi.Int32 Function()>(
  assetId: _asset,
  symbol: 'fastlottie_surface_host_ring_slots',
  isLeaf: true,
)
external int _surfaceHostRingSlots();

@ffi.Native<ffi.Int64 Function(ffi.Int32, ffi.Int32, ffi.Pointer<ffi.Int64>)>(
  assetId: _asset,
  symbol: 'fastlottie_surface_host_create',
)
external int _surfaceHostCreate(
  int width,
  int height,
  ffi.Pointer<ffi.Int64> outObjPtr,
);

@ffi.Native<ffi.Void Function(ffi.Int64, ffi.Int32)>(
  assetId: _asset,
  symbol: 'fastlottie_surface_host_dispose',
)
external void _surfaceHostDispose(int textureId, int immediate);

@ffi.Native<ffi.Void Function()>(
  assetId: _asset,
  symbol: 'fastlottie_surface_host_trim_pool',
)
external void _surfaceHostTrimPool();

final bool isSharedNativeCacheSupported = _probeSharedCache();

bool _probeSharedCache() {
  try {
    _cacheRamBytes(0);
    return true;
  } catch (_) {
    return false;
  }
}

Uint8List _keyScratch = Uint8List(256);

Uint8List _encodeKeyLeaf(String key) {
  final encoded = utf8.encode(key);
  final needed = encoded.length + 1;
  if (_keyScratch.length < needed) {
    _keyScratch = Uint8List(needed * 2);
  }
  _keyScratch.setRange(0, encoded.length, encoded);
  _keyScratch[encoded.length] = 0;
  return _keyScratch;
}

int sharedNativeCacheCreate(int maxRamBytes) =>
    isSharedNativeCacheSupported ? _cacheCreate(maxRamBytes) : 0;

void sharedNativeCacheClear(int cacheId) {
  if (isSharedNativeCacheSupported && cacheId != 0) _cacheClear(cacheId);
}

void sharedNativeCacheDestroy(int cacheId) {
  if (isSharedNativeCacheSupported && cacheId != 0) _cacheDestroy(cacheId);
}

void sharedNativeCacheSetBudget(int cacheId, int maxRamBytes) {
  if (isSharedNativeCacheSupported && cacheId != 0) {
    _cacheSetBudget(cacheId, maxRamBytes);
  }
}

void sharedNativeCacheEvictEntry(int cacheId, String entryKey) {
  if (!isSharedNativeCacheSupported || cacheId == 0) return;
  final buf = _encodeKeyLeaf(entryKey);
  _cacheEvictEntry(cacheId, buf.address);
}

int sharedNativeCacheRamBytes(int cacheId) =>
    isSharedNativeCacheSupported && cacheId != 0 ? _cacheRamBytes(cacheId) : 0;

bool sharedNativeCacheHasAllFrames(
  int cacheId,
  String entryKey,
  int totalFrames,
) {
  if (!isSharedNativeCacheSupported || cacheId == 0) return false;
  final buf = _encodeKeyLeaf(entryKey);
  return _cacheHasAllFrames(cacheId, buf.address, totalFrames) != 0;
}

bool sharedNativeCacheStoreFromU32(
  int cacheId,
  String entryKey,
  int frameIdx,
  int totalFrames,
  Uint32List srcBgra,
  int width,
  int height, {
  bool computeFingerprint = true,
  Uint32List? outMeta6,
}) {
  if (!isSharedNativeCacheSupported || cacheId == 0) return false;
  final buf = _encodeKeyLeaf(entryKey);
  if (outMeta6 != null) {
    return _cacheStoreFromU32(
          cacheId,
          buf.address,
          frameIdx,
          totalFrames,
          srcBgra.address,
          width,
          height,
          computeFingerprint ? 1 : 0,
          outMeta6.address,
        ) !=
        0;
  }
  return _cacheStoreFromU32(
        cacheId,
        buf.address,
        frameIdx,
        totalFrames,
        srcBgra.address,
        width,
        height,
        computeFingerprint ? 1 : 0,
        ffi.nullptr,
      ) !=
      0;
}

bool sharedNativeCachePeekMeta(
  int cacheId,
  String entryKey,
  int frameIdx,
  Int32List outMeta7,
) {
  if (!isSharedNativeCacheSupported || cacheId == 0) return false;
  final buf = _encodeKeyLeaf(entryKey);
  return _cachePeekMeta(cacheId, buf.address, frameIdx, outMeta7.address) != 0;
}

bool sharedNativeCacheDecodeToU32(
  int cacheId,
  String entryKey,
  int frameIdx,
  Uint32List dstU32,
  int dstBaseOffset,
  int dstStride,
  int offsetX,
  int offsetY, {
  bool skipZeroRuns = false,
}) {
  if (!isSharedNativeCacheSupported || cacheId == 0) return false;
  final buf = _encodeKeyLeaf(entryKey);
  return _cacheDecodeToU32(
        cacheId,
        buf.address,
        frameIdx,
        dstU32.address,
        dstBaseOffset,
        dstStride,
        offsetX,
        offsetY,
        skipZeroRuns ? 1 : 0,
      ) !=
      0;
}

int nativeSurfaceRegister(int nativeWindowPtr, int width, int height) =>
    isSharedNativeCacheSupported
    ? _surfaceRegister(nativeWindowPtr, width, height)
    : 0;

void nativeSurfaceClose(int handle) {
  if (isSharedNativeCacheSupported && handle != 0) _surfaceClose(handle);
}

int nativeSurfacePresentRawAddress(
  int handle,
  int bgraRawAddress,
  int width,
  int height,
) {
  if (!isSharedNativeCacheSupported || handle == 0 || bgraRawAddress == 0) {
    return -1;
  }
  return _surfacePresentU32(
    handle,
    ffi.Pointer<ffi.Uint32>.fromAddress(bgraRawAddress),
    width,
    height,
  );
}

bool nativeSurfaceHostIsAttached() =>
    isSharedNativeCacheSupported && _surfaceHostIsAttached() != 0;

int nativeSurfaceHostRingSlots() =>
    isSharedNativeCacheSupported ? _surfaceHostRingSlots() : 4;

({int textureId, int nativeObjPtr})? nativeSurfaceHostCreate(
  int width,
  int height,
) {
  if (!isSharedNativeCacheSupported || width <= 0 || height <= 0) return null;
  final outPtr = _hostCreateOutPtr;
  outPtr.value = 0;
  final tid = _surfaceHostCreate(width, height, outPtr);
  final objPtr = outPtr.value;
  if (tid < 0 || objPtr == 0) {
    if (tid >= 0) _surfaceHostDispose(tid, 1);
    return null;
  }
  return (textureId: tid, nativeObjPtr: objPtr);
}

void nativeSurfaceHostDispose(int textureId, {required bool immediate}) {
  if (!isSharedNativeCacheSupported || textureId < 0) return;
  _surfaceHostDispose(textureId, immediate ? 1 : 0);
}

void nativeSurfaceHostTrimPool() {
  if (!isSharedNativeCacheSupported) return;
  _surfaceHostTrimPool();
}

final ffi.Pointer<ffi.Int64> _hostCreateOutPtr = pkg_ffi.calloc<ffi.Int64>(1);
ffi.Pointer<ffi.Uint8> _presentKeyBuf = ffi.nullptr;
int _presentKeyCap = 0;

ffi.Pointer<ffi.Uint8> _encodeKeyNative(String key) {
  final encoded = utf8.encode(key);
  final needed = encoded.length + 1;
  if (_presentKeyCap < needed) {
    if (_presentKeyBuf != ffi.nullptr) pkg_ffi.malloc.free(_presentKeyBuf);
    _presentKeyCap = needed < 128 ? 256 : needed * 2;
    _presentKeyBuf = pkg_ffi.malloc<ffi.Uint8>(_presentKeyCap);
  }
  final view = _presentKeyBuf.asTypedList(needed);
  view.setRange(0, encoded.length, encoded);
  view[encoded.length] = 0;
  return _presentKeyBuf;
}

int sharedNativeCachePresentSurfaceRaw(
  int cacheId,
  String entryKey,
  int frameIdx,
  int surfaceHandle,
  int width,
  int height, {
  int scratchRawAddress = 0,
  int scratchCapPixels = 0,
}) {
  if (!isSharedNativeCacheSupported || cacheId == 0 || surfaceHandle == 0) {
    return 0;
  }
  final keyPtr = _encodeKeyNative(entryKey);
  return _cachePresentSurface(
    cacheId,
    keyPtr,
    frameIdx,
    surfaceHandle,
    width,
    height,
    scratchRawAddress != 0
        ? ffi.Pointer<ffi.Uint32>.fromAddress(scratchRawAddress)
        : ffi.nullptr,
    scratchCapPixels,
  );
}
