import 'dart:typed_data';

const bool isSharedNativeCacheSupported = false;

int sharedNativeCacheCreate(int maxRamBytes) => 0;

void sharedNativeCacheClear(int cacheId) {}

void sharedNativeCacheDestroy(int cacheId) {}

void sharedNativeCacheSetBudget(int cacheId, int maxRamBytes) {}

void sharedNativeCacheEvictEntry(int cacheId, String entryKey) {}

int sharedNativeCacheRamBytes(int cacheId) => 0;

bool sharedNativeCacheHasAllFrames(
  int cacheId,
  String entryKey,
  int totalFrames,
) => false;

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
}) => false;

bool sharedNativeCachePeekMeta(
  int cacheId,
  String entryKey,
  int frameIdx,
  Int32List outMeta7,
) => false;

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
}) => false;

int nativeSurfaceRegister(int nativeWindowPtr, int width, int height) => 0;

void nativeSurfaceClose(int handle) {}

int nativeSurfacePresentRawAddress(
  int handle,
  int bgraRawAddress,
  int width,
  int height,
) => -1;

bool nativeSurfaceHostIsAttached() => false;

int nativeSurfaceHostRingSlots() => 4;

({int textureId, int nativeObjPtr})? nativeSurfaceHostCreate(
  int width,
  int height,
) => null;

void nativeSurfaceHostDispose(int textureId, {required bool immediate}) {}

void nativeSurfaceHostTrimPool() {}

int sharedNativeCachePresentSurfaceRaw(
  int cacheId,
  String entryKey,
  int frameIdx,
  int surfaceHandle,
  int width,
  int height, {
  int scratchRawAddress = 0,
  int scratchCapPixels = 0,
}) => 0;
