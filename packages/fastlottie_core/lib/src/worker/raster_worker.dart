import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/kernels.dart';

import '../../decoding.dart';
import '../cache/bitstream_cache.dart';
import '../cache/cache_codec_stub.dart'
    if (dart.library.ffi) '../cache/cache_codec_io.dart';
import '../cache/lz4.dart';
import '../cache/rle32.dart';
import '../cache/shared_native_cache_stub.dart'
    if (dart.library.ffi) '../cache/shared_native_cache_io.dart';
import '../platform/isolate_stub.dart'
    if (dart.library.io) '../platform/isolate_io.dart';
import '../platform/worker_cancel_stub.dart'
    if (dart.library.ffi) '../platform/worker_cancel_io.dart';
import '../renderer/raster_core.dart';
import '../scene/options.dart';
import 'worker_messages.dart';

const _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');
const _isBrowserWorker = bool.fromEnvironment('FASTLOTTIE_BROWSER_WORKER');

void _unpackU32ToU8(Uint32List src, int pxCount, Uint8List dst) {
  var i = 0;
  var bp = 0;
  final end4 = pxCount - 3;
  while (i < end4) {
    final v0 = src[i];
    dst[bp] = v0;
    dst[bp + 1] = v0 >>> 8;
    dst[bp + 2] = v0 >>> 16;
    dst[bp + 3] = v0 >>> 24;
    final v1 = src[i + 1];
    dst[bp + 4] = v1;
    dst[bp + 5] = v1 >>> 8;
    dst[bp + 6] = v1 >>> 16;
    dst[bp + 7] = v1 >>> 24;
    final v2 = src[i + 2];
    dst[bp + 8] = v2;
    dst[bp + 9] = v2 >>> 8;
    dst[bp + 10] = v2 >>> 16;
    dst[bp + 11] = v2 >>> 24;
    final v3 = src[i + 3];
    dst[bp + 12] = v3;
    dst[bp + 13] = v3 >>> 8;
    dst[bp + 14] = v3 >>> 16;
    dst[bp + 15] = v3 >>> 24;
    i += 4;
    bp += 16;
  }
  while (i < pxCount) {
    final v = src[i++];
    dst[bp] = v;
    dst[bp + 1] = v >>> 8;
    dst[bp + 2] = v >>> 16;
    dst[bp + 3] = v >>> 24;
    bp += 4;
  }
}

// A scene is only needed while a vector miss is in flight or a clip is still
// warming frames. Twenty-four covers a full picker/chat viewport per shard
// without thrashing; a finished entry is dropped once every frame is cached.
const int maxWorkerScenes = 24;

int resolveWorkerSourceIndex(int sampleIdx, int totalFrames, double frameStep) {
  if (frameStep <= 0.0 || totalFrames <= 1) return 0;
  return math
      .min(sampleIdx * frameStep, totalFrames - 1.0)
      .floor()
      .clamp(0, totalFrames - 1);
}

// The transparent guard pixel protects bilinear filtering. Quantized sizes
// improve texture reuse and align the row pitch for larger strips.
({int x, int y, int width, int height}) _stripCrop(
  int width,
  int height,
  int minX,
  int minY,
  int maxX,
  int maxY,
) {
  final left = math.max(0, minX - 1);
  final top = math.max(0, minY - 1);
  final rawWidth = math.min(width, maxX + 2) - left;
  final rawHeight = math.min(height, maxY + 2) - top;
  final alignW = width <= 64 ? 8 : 32;
  final alignH = height <= 64 ? 8 : 32;
  final cropW = math.min(width, ((rawWidth + alignW - 1) ~/ alignW) * alignW);
  final cropH = math.min(height, ((rawHeight + alignH - 1) ~/ alignH) * alignH);
  return (
    x: math.min(left, width - cropW),
    y: math.min(top, height - cropH),
    width: cropW,
    height: cropH,
  );
}

void softwareWorkerEntry(WorkerEndpoint endpoint) {
  final ws = RasterWorkspace();
  final failedScenes = <String, String>{};
  final store = BitstreamStore(rasterVersion: rasterSemanticsVersion);
  final lz4 = Lz4Scratch();
  final scenes = <String, RasterScene>{};
  int? sourceId;
  RasterScene? template;
  final sceneEntries =
      <String, Map<String, ({int requiredFrames, int lastTouch})>>{};
  final sceneTouchCounts = <String, int>{};
  const staleSceneEntryAge = 32;
  final telemetryClock = fastlottieTelemetryEnabled
      ? (Stopwatch()..start())
      : null;
  const defaultPixelCap = 256 * 256;
  const softPixelCap = 512 * 512;
  final pixels = NativePixelBuffer(defaultPixelCap);
  var croppedU32 = Uint32List(0);
  var smallPixelStreak = 0;
  var warmHitStreak = 0;
  var sharedCacheId = 0;
  // Reusable concrete WasmGC byte/pixel scratch buffers so dart2wasm avoids
  // cross-type Uint8List.sublistView(Uint32List) (6x-40x slower) and
  // NativePixelBuffer.slice Uint32List views (TFA polymorphism).
  var wasmFrameBytes = Uint8List(0);
  var wasmStripU32 = Uint32List(0);
  NativePixelBuffer? wasmSlotPixels;

  Uint32List ensureCroppedU32(int count) {
    if (croppedU32.length < count) {
      var cap = math.max(defaultPixelCap, croppedU32.length);
      while (cap < count) {
        cap *= 2;
      }
      smallPixelStreak = 0;
      croppedU32 = Uint32List(cap);
    }
    return croppedU32;
  }

  Uint8List ensureWasmFrameBytes(int byteCount) {
    if (wasmFrameBytes.length < byteCount) {
      var cap = math.max(defaultPixelCap * 4, wasmFrameBytes.length);
      while (cap < byteCount) {
        cap *= 2;
      }
      wasmFrameBytes = Uint8List(cap);
    }
    return wasmFrameBytes;
  }

  Uint32List ensureWasmStripU32(int pxCount) {
    if (wasmStripU32.length < pxCount) {
      var cap = math.max(defaultPixelCap, wasmStripU32.length);
      while (cap < pxCount) {
        cap *= 2;
      }
      wasmStripU32 = Uint32List(cap);
    }
    return wasmStripU32;
  }

  NativePixelBuffer ensureWasmSlotPixels(int count) {
    var slot = wasmSlotPixels;
    if (slot == null) {
      return wasmSlotPixels = NativePixelBuffer(
        math.max(defaultPixelCap, count),
      );
    }
    if (slot.typedList.length < count) {
      var cap = math.max(defaultPixelCap, slot.typedList.length);
      while (cap < count) {
        cap *= 2;
      }
      slot.reallocate(cap, 0);
    }
    return slot;
  }

  (int, int, int) frameTelemetry(
    int startedMicros,
    ({int calls, int copiedBytes}) beforeNative,
    int beforeGeometryCalls,
  ) {
    if (!fastlottieTelemetryEnabled) return const (0, 0, 0);
    final afterNative = readNativeKernelTelemetry();
    return (
      telemetryClock!.elapsedMicroseconds - startedMicros,
      afterNative.calls -
          beforeNative.calls +
          nativeGeometryKernelCalls -
          beforeGeometryCalls,
      afterNative.copiedBytes - beforeNative.copiedBytes,
    );
  }

  void ensurePixels(int count) {
    if (pixels.typedList.length < count) {
      var cap = math.max(defaultPixelCap, pixels.typedList.length);
      while (cap < count) {
        cap *= 2;
      }
      smallPixelStreak = 0;
      pixels.reallocate(cap, 0);
    }
  }

  Uint8List pixelBytes(int count) =>
      Uint8List.sublistView(pixels.typedList, 0, count);

  // postMessage detaches a browser worker's output, so write cropped strips
  // directly to a dedicated buffer. Inline and isolate workers reuse scratch.
  Uint32List croppedOutput(int count) =>
      _isBrowserWorker ? Uint32List(count) : ensureCroppedU32(count);

  Object packCroppedOutput(Uint32List words, int count) {
    final bytes = Uint8List.sublistView(words, 0, count);
    return _isBrowserWorker ? bytes : packBytesForIsolate(bytes);
  }

  void recordPixelUse(int pxCount) {
    final oversizedPixels =
        pixels.typedList.length > softPixelCap ||
        croppedU32.length > softPixelCap;
    final oversizedWasm =
        _isWasm &&
        (wasmFrameBytes.length > softPixelCap * 4 ||
            wasmStripU32.length > softPixelCap ||
            (wasmSlotPixels?.typedList.length ?? 0) > softPixelCap);
    if (!oversizedPixels && !oversizedWasm) {
      smallPixelStreak = 0;
      return;
    }
    if (pxCount <= defaultPixelCap) {
      if (++smallPixelStreak >= 16) {
        smallPixelStreak = 0;
        if (pixels.typedList.length > softPixelCap) {
          pixels.reallocate(defaultPixelCap, 0);
        }
        if (croppedU32.length > softPixelCap) {
          croppedU32 = Uint32List(defaultPixelCap);
        }
        if (_isWasm) {
          if (wasmFrameBytes.length > softPixelCap * 4) {
            wasmFrameBytes = Uint8List(defaultPixelCap * 4);
          }
          if (wasmStripU32.length > softPixelCap) {
            wasmStripU32 = Uint32List(defaultPixelCap);
          }
          if ((wasmSlotPixels?.typedList.length ?? 0) > softPixelCap) {
            wasmSlotPixels!.reallocate(defaultPixelCap, 0);
          }
        }
      }
    } else {
      smallPixelStreak = 0;
    }
  }

  void recordWarmHit() {
    if (++warmHitStreak == 16) {
      ws.trimScratch(aggressive: true);
      if (croppedU32.length > defaultPixelCap) {
        croppedU32 = Uint32List(0);
      }
    }
  }

  void releaseSceneIfSharedCached(
    String contentKey,
    String entryKey,
    int totalFrames, {
    required bool poster,
  }) {
    if (sharedCacheId == 0 || !scenes.containsKey(contentKey)) return;
    if (!sharedNativeCacheHasAllFrames(
      sharedCacheId,
      entryKey,
      poster ? 1 : totalFrames,
    )) {
      return;
    }
    sceneEntries.remove(contentKey);
    sceneTouchCounts.remove(contentKey);
    final scene = scenes.remove(contentKey);
    if (scene != null) {
      ws.releaseScene(scene);
      ws.trimScratch(aggressive: true);
    }
  }

  void touchSceneEntry(
    String contentKey,
    String entryKey,
    int totalFrames, {
    required bool poster,
  }) {
    final scene = scenes.remove(contentKey);
    if (scene == null) return;
    scenes[contentKey] = scene;
    final seq = (sceneTouchCounts[contentKey] ?? 0) + 1;
    sceneTouchCounts[contentKey] = seq;
    final tracked = sceneEntries[contentKey] ??=
        <String, ({int requiredFrames, int lastTouch})>{};
    final req = poster ? 1 : totalFrames;
    final prev = tracked[entryKey];
    tracked[entryKey] = (
      requiredFrames: prev == null ? req : math.max(prev.requiredFrames, req),
      lastTouch: seq,
    );
    if (tracked.length > 1) {
      tracked.removeWhere(
        (key, info) =>
            key != entryKey && seq - info.lastTouch > staleSceneEntryAge,
      );
    }
  }

  void releaseSceneIfCached(
    String contentKey,
    String entryKey,
    int totalFrames, {
    required bool poster,
  }) {
    if (!scenes.containsKey(contentKey)) return;
    final tracked = sceneEntries[contentKey];
    if (tracked != null && tracked.isNotEmpty) {
      for (final entry in tracked.entries) {
        if (!store.hasAllFrames(entry.key, entry.value.requiredFrames)) return;
      }
    } else if (!store.hasAllFrames(entryKey, poster ? 1 : totalFrames)) {
      return;
    }
    sceneEntries.remove(contentKey);
    sceneTouchCounts.remove(contentKey);
    final scene = scenes.remove(contentKey);
    if (scene == null) return;
    // Coverage entries keep compiled draws and masked layers alive after
    // the scene map drops them.
    ws.releaseScene(scene);
  }

  void register(String key, RasterScene scene) {
    final previous = scenes.remove(key);
    if (previous != null) ws.releaseScene(previous);
    sceneEntries.remove(key);
    sceneTouchCounts.remove(key);
    failedScenes.remove(key);
    while (scenes.length >= maxWorkerScenes) {
      final oldestKey = scenes.keys.first;
      final oldest = scenes.remove(oldestKey)!;
      sceneEntries.remove(oldestKey);
      sceneTouchCounts.remove(oldestKey);
      ws.releaseScene(oldest);
    }
    scenes[key] = scene;
  }

  void reportMissing(int id, String key) {
    final error = failedScenes[key];
    endpoint.send(
      error == null
          ? (repSceneMissing, requestId: id, contentKey: key)
          : (repFrameError, requestId: id, message: error),
    );
  }

  final sharedPeekMeta = Int32List(7);

  void renderSurfaceJob({
    required int reqId,
    required String entryKey,
    required String contentKey,
    required int frameIndex,
    required double startFrame,
    required double frameStep,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int surfaceHandle,
  }) {
    try {
      final srcIdx = resolveWorkerSourceIndex(
        frameIndex,
        totalFrames,
        frameStep,
      );
      final pxCount = width * height;
      final cacheOnly = surfaceHandle == 0;
      if (cacheOnly) {
        if (sharedCacheId != 0 &&
            sharedNativeCachePeekMeta(
              sharedCacheId,
              entryKey,
              srcIdx,
              sharedPeekMeta,
            )) {
          recordWarmHit();
          endpoint.send((
            repSurfaceReady,
            requestId: reqId,
            frameIndex: frameIndex,
            presented: false,
            vectorCount: 0,
            compressedCount: 1,
            renderMicros: 0,
          ));
          return;
        }
      } else if (sharedCacheId != 0) {
        final scratchAddr = pixels.typedList.length >= pxCount
            ? pixels.rawAddress
            : 0;
        final scratchCap = scratchAddr != 0 ? pixels.typedList.length : 0;
        final hitRes = sharedNativeCachePresentSurfaceRaw(
          sharedCacheId,
          entryKey,
          srcIdx,
          surfaceHandle,
          width,
          height,
          scratchRawAddress: scratchAddr,
          scratchCapPixels: scratchCap,
        );
        if (hitRes != 0) {
          recordWarmHit();
          releaseSceneIfSharedCached(
            contentKey,
            entryKey,
            totalFrames,
            poster: poster,
          );
          endpoint.send((
            repSurfaceReady,
            requestId: reqId,
            frameIndex: frameIndex,
            presented: hitRes > 0,
            vectorCount: 0,
            compressedCount: hitRes > 0 ? 1 : 0,
            renderMicros: 0,
          ));
          return;
        }
      }

      if (store.diskCacheDirectory != null) {
        ensurePixels(pxCount);
        if (store.tryReadFrameU32(
          entryKey: entryKey,
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: poster,
          frameIndex: srcIdx,
          dstPixels: pixels.typedList,
        )) {
          final pres = cacheOnly
              ? 0
              : nativeSurfacePresentRawAddress(
                  surfaceHandle,
                  pixels.rawAddress,
                  width,
                  height,
                );
          if (sharedCacheId != 0) {
            sharedNativeCacheStoreFromU32(
              sharedCacheId,
              entryKey,
              srcIdx,
              totalFrames,
              pixels.typedList,
              width,
              height,
              computeFingerprint: false,
            );
          }
          recordWarmHit();
          endpoint.send((
            repSurfaceReady,
            requestId: reqId,
            frameIndex: frameIndex,
            presented: pres > 0,
            vectorCount: 0,
            compressedCount: (cacheOnly || pres > 0) ? 1 : 0,
            renderMicros: 0,
          ));
          return;
        }
      }

      final scene = scenes[contentKey];
      if (scene == null) {
        reportMissing(reqId, contentKey);
        return;
      }

      final useCanon =
          !poster &&
          totalFrames > 1 &&
          scene.hasCanonicalSourceFrames &&
          srcIdx >= 0 &&
          srcIdx < totalFrames;
      final canonIdx = useCanon
          ? scene.canonicalSourceFrame(srcIdx, totalFrames)
          : srcIdx;
      if (canonIdx != srcIdx && sharedCacheId != 0) {
        if (cacheOnly) {
          if (sharedNativeCachePeekMeta(
            sharedCacheId,
            entryKey,
            canonIdx,
            sharedPeekMeta,
          )) {
            recordWarmHit();
            endpoint.send((
              repSurfaceReady,
              requestId: reqId,
              frameIndex: frameIndex,
              presented: false,
              vectorCount: 0,
              compressedCount: 1,
              renderMicros: 0,
            ));
            return;
          }
        } else {
          final scratchAddr = pixels.typedList.length >= pxCount
              ? pixels.rawAddress
              : 0;
          final scratchCap = scratchAddr != 0 ? pixels.typedList.length : 0;
          final hitCanon = sharedNativeCachePresentSurfaceRaw(
            sharedCacheId,
            entryKey,
            canonIdx,
            surfaceHandle,
            width,
            height,
            scratchRawAddress: scratchAddr,
            scratchCapPixels: scratchCap,
          );
          if (hitCanon != 0) {
            recordWarmHit();
            endpoint.send((
              repSurfaceReady,
              requestId: reqId,
              frameIndex: frameIndex,
              presented: hitCanon > 0,
              vectorCount: 0,
              compressedCount: hitCanon > 0 ? 1 : 0,
              renderMicros: 0,
            ));
            return;
          }
        }
      }

      warmHitStreak = 0;
      touchSceneEntry(contentKey, entryKey, totalFrames, poster: poster);
      ensurePixels(pxCount);
      final renderFrame = (poster || frameStep <= 0.0 || totalFrames <= 1)
          ? startFrame
          : scene.start + canonIdx;
      final startedMicros = fastlottieTelemetryEnabled
          ? telemetryClock!.elapsedMicroseconds
          : 0;
      renderSceneSoftware(scene, renderFrame, pixels, width, height, ws);
      final renderMicros = fastlottieTelemetryEnabled
          ? telemetryClock!.elapsedMicroseconds - startedMicros
          : 0;
      // Present immediately to ANativeWindow before compressing to minimize latency.
      final pres = cacheOnly
          ? 0
          : nativeSurfacePresentRawAddress(
              surfaceHandle,
              pixels.rawAddress,
              width,
              height,
            );
      if (sharedCacheId != 0) {
        sharedNativeCacheStoreFromU32(
          sharedCacheId,
          entryKey,
          srcIdx,
          totalFrames,
          pixels.typedList,
          width,
          height,
          computeFingerprint: false,
        );
        if (canonIdx != srcIdx) {
          sharedNativeCacheStoreFromU32(
            sharedCacheId,
            entryKey,
            canonIdx,
            totalFrames,
            pixels.typedList,
            width,
            height,
            computeFingerprint: false,
          );
        }
        releaseSceneIfSharedCached(
          contentKey,
          entryKey,
          totalFrames,
          poster: poster,
        );
      }
      recordPixelUse(pxCount);
      endpoint.send((
        repSurfaceReady,
        requestId: reqId,
        frameIndex: frameIndex,
        presented: pres > 0,
        vectorCount: 1,
        compressedCount: 0,
        renderMicros: renderMicros,
      ));
    } catch (error) {
      endpoint.send((
        repFrameError,
        requestId: reqId,
        message: error.toString(),
      ));
    }
  }

  void renderStripJob({
    required int reqId,
    required String entryKey,
    required String contentKey,
    required int stripStart,
    required int stripCount,
    required double startFrame,
    required double frameStep,
    required int width,
    required int height,
    required int totalFrames,
    required bool poster,
    required int cancelSlot,
    required int cancelToken,
  }) {
    try {
      if (cancelSlot >= 0 && nativeCancelSlotLoad(cancelSlot) != cancelToken) {
        endpoint.send((
          repStripCancelled,
          requestId: reqId,
          workerRamBytes: store.ramBytes,
        ));
        return;
      }
      // Warm-strip L1 FLR32 fast path: when all slots are resident in L1 RAM,
      // peek bboxes, compact duplicates on compressed FLR32 payloads, compute
      // the 16px-aligned union crop rect, and decode straight into the final
      // cropped output buffer without touching a full-frame staging buffer.
      final warmRefs = List<RamFrameRef?>.filled(stripCount, null);
      var allWarmRam = true;
      for (var j = 0; j < stripCount; j++) {
        final srcIdx = resolveWorkerSourceIndex(
          stripStart + j,
          totalFrames,
          frameStep,
        );
        final ref = store.peekRamFrame(entryKey, srcIdx);
        if (ref == null) {
          allWarmRam = false;
          break;
        }
        warmRefs[j] = ref;
      }

      if (allWarmRam) {
        final warmSlotMap = Uint8List(stripCount);
        final uniqueRefs = <RamFrameRef>[];
        var warmHasNonEmpty = false;
        var warmUnionMinX = width;
        var warmUnionMinY = height;
        var warmUnionMaxX = -1;
        var warmUnionMaxY = -1;

        for (var j = 0; j < stripCount; j++) {
          final ref = warmRefs[j]!;
          var matched = -1;
          for (var u = 0; u < uniqueRefs.length; u++) {
            final prev = uniqueRefs[u];
            if (identical(prev.payloadIdentity, ref.payloadIdentity) ||
                (prev.isEmpty && ref.isEmpty) ||
                ((ref.fpHi != 0 || ref.fpLo != 0) &&
                    prev.fpHi == ref.fpHi &&
                    prev.fpLo == ref.fpLo &&
                    prev.payloadEquals(ref))) {
              matched = u;
              break;
            }
          }
          if (matched >= 0) {
            warmSlotMap[j] = matched;
          } else {
            final u = uniqueRefs.length;
            uniqueRefs.add(ref);
            warmSlotMap[j] = u;
            if (!ref.isEmpty) {
              warmHasNonEmpty = true;
              if (ref.minX < warmUnionMinX) warmUnionMinX = ref.minX;
              if (ref.minY < warmUnionMinY) warmUnionMinY = ref.minY;
              if (ref.maxX > warmUnionMaxX) warmUnionMaxX = ref.maxX;
              if (ref.maxY > warmUnionMaxY) warmUnionMaxY = ref.maxY;
            }
          }
        }

        if (!warmHasNonEmpty) {
          endpoint.send((
            repStripReady,
            requestId: reqId,
            entryKey: entryKey,
            stripStart: stripStart,
            stripCount: stripCount,
            pixels: Uint8List(0),
            vectorCount: 0,
            compressedCount: stripCount,
            entryDiskBytes: -1,
            workerRamBytes: store.ramBytes,
            stripWidth: 0,
            stripHeight: 0,
            renderMicros: 0,
            kernelCalls: 0,
            geometryCopyBytes: 0,
            transferBytes: 0,
            fpHi: 0,
            fpLo: 0,
            cropX: 0,
            cropY: 0,
            cropW: 0,
            cropH: 0,
            uniqueCount: 0,
            slotMap: null,
          ));
          return;
        }

        final (x: cropX, y: cropY, width: cropW, height: cropH) = _stripCrop(
          width,
          height,
          warmUnionMinX,
          warmUnionMinY,
          warmUnionMaxX,
          warmUnionMaxY,
        );

        final uniqueCount = uniqueRefs.length;
        final outPadY = uniqueCount > 1 ? 1 : 0;
        final outStripHeight =
            uniqueCount * cropH + (uniqueCount - 1) * outPadY;
        final outPxCount = cropW * outStripHeight;
        final outByteCount = outPxCount << 2;

        var decodeOk = true;
        Uint8List? wasmPackedOut;
        Uint32List? nativeOutU32;
        if (_isWasm) {
          // Fresh Uint8List is zero-initialized: decode FLR32 directly to
          // BGRA8888 bytes with skipZeroRuns (zero outU32, zero unpack pass).
          final outBytes = Uint8List(outByteCount);
          for (var u = 0; u < uniqueCount; u++) {
            final ref = uniqueRefs[u];
            final dstBase = u * (cropH + outPadY) * cropW;
            final ok = store.decodeRamFrameStridedToBytes(
              ref,
              dstBytes: outBytes,
              dstBasePx: dstBase,
              dstStridePx: cropW,
              dstX: ref.isEmpty ? 0 : ref.minX - cropX,
              dstY: ref.isEmpty ? 0 : ref.minY - cropY,
              skipZeroRuns: true,
            );
            if (!ok) {
              decodeOk = false;
              break;
            }
          }
          wasmPackedOut = outBytes;
        } else {
          final outU32 = croppedOutput(outPxCount);
          for (var u = 0; u < uniqueCount; u++) {
            final ref = uniqueRefs[u];
            final dstBase = u * (cropH + outPadY) * cropW;
            final preZero =
                ref.isEmpty || ref.cropW < cropW || ref.cropH < cropH;
            if (preZero && !_isBrowserWorker) {
              Rle32Codec.zeroFillU32(outU32, dstBase, cropW * cropH);
            }
            final ok = store.decodeRamFrameStrided(
              ref,
              dst: outU32,
              dstBaseOffset: dstBase,
              dstStride: cropW,
              dstX: ref.isEmpty ? 0 : ref.minX - cropX,
              dstY: ref.isEmpty ? 0 : ref.minY - cropY,
              skipZeroRuns: preZero || _isBrowserWorker,
            );
            if (!ok) {
              decodeOk = false;
              break;
            }
            if (!_isBrowserWorker && outPadY > 0 && u + 1 < uniqueCount) {
              final padStart = dstBase + cropH * cropW;
              Rle32Codec.zeroFillU32(outU32, padStart, cropW);
            }
          }
          nativeOutU32 = outU32;
        }

        if (decodeOk) {
          final Object packed = _isWasm
              ? wasmPackedOut!
              : packCroppedOutput(nativeOutU32!, outPxCount);

          var hasStripFp = store.computeFingerprints;
          var stripFpHi = 0x9E3779B9;
          var stripFpLo = 0x85EBCA6B;
          if (hasStripFp) {
            for (var u = 0; u < uniqueCount; u++) {
              final sHi = uniqueRefs[u].fpHi;
              final sLo = uniqueRefs[u].fpLo;
              if (sHi == 0 && sLo == 0) {
                hasStripFp = false;
                break;
              }
              (stripFpHi, stripFpLo) = BitstreamStore.mixStripFingerprint(
                stripFpHi,
                stripFpLo,
                sHi,
                sLo,
              );
            }
          }
          final int fpHi;
          final int fpLo;
          if (!hasStripFp) {
            fpHi = 0;
            fpLo = 0;
          } else {
            (stripFpHi, stripFpLo) = BitstreamStore.mixStripFingerprint(
              stripFpHi,
              stripFpLo,
              (cropX & 0xFFFF) | ((cropY & 0xFFFF) << 16),
              (cropW & 0xFFFF) | ((cropH & 0xFFFF) << 16),
            );
            (fpHi, fpLo) = BitstreamStore.finalizeStripFingerprint(
              stripFpHi,
              stripFpLo,
              uniqueCount,
            );
          }

          endpoint.send((
            repStripReady,
            requestId: reqId,
            entryKey: entryKey,
            stripStart: stripStart,
            stripCount: stripCount,
            pixels: packed,
            vectorCount: 0,
            compressedCount: stripCount,
            entryDiskBytes: -1,
            workerRamBytes: store.ramBytes,
            stripWidth: cropW,
            stripHeight: outStripHeight,
            renderMicros: 0,
            kernelCalls: 0,
            geometryCopyBytes: 0,
            transferBytes: outByteCount,
            fpHi: fpHi,
            fpLo: fpLo,
            cropX: cropX,
            cropY: cropY,
            cropW: cropW,
            cropH: cropH,
            uniqueCount: uniqueCount,
            slotMap: uniqueCount == stripCount ? null : warmSlotMap,
          ));
          recordPixelUse(outPxCount);
          releaseSceneIfCached(
            contentKey,
            entryKey,
            totalFrames,
            poster: poster,
          );
          return;
        }
      }

      final padY = stripCount > 1 ? 1 : 0;
      final fullStripHeight = stripCount * height + (stripCount - 1) * padY;
      final fullPxCount = width * fullStripHeight;
      final singleFramePx = width * height;
      if (_isWasm) {
        ensureWasmStripU32(fullPxCount);
      } else {
        ensurePixels(fullPxCount);
      }
      // Fetch fresh view each time: on JS C-Wasm, Wasm memory.grow during
      // renderSceneSoftware detaches previously captured typedList views.
      Uint32List workingU32() => _isWasm ? wasmStripU32 : pixels.typedList;

      var vectorRenderedCount = 0;
      var compressedHitCount = 0;
      var latestDiskBytes = -1;
      var renderMicros = 0;
      var kernelCalls = 0;
      var geometryCopyBytes = 0;

      // Per-strip unique-slot compaction state (bounded by stripCount).
      final slotMap = Uint8List(stripCount);
      final uniqueSlotPxOffsets = List<int>.filled(stripCount, 0);
      final uniqueFpHi = List<int>.filled(stripCount, 0);
      final uniqueFpLo = List<int>.filled(stripCount, 0);
      final uniqueEmpty = List<bool>.filled(stripCount, false);
      final uniqueMinX = List<int>.filled(stripCount, 0);
      final uniqueMinY = List<int>.filled(stripCount, 0);
      final uniqueMaxX = List<int>.filled(stripCount, 0);
      final uniqueMaxY = List<int>.filled(stripCount, 0);
      var uniqueCount = 0;
      var firstEmptyUnique = -1;
      var hasNonEmpty = false;
      var unionMinX = width;
      var unionMinY = height;
      var unionMaxX = -1;
      var unionMaxY = -1;

      int findMatchingUniqueSlot({
        required int curSlotPxOffset,
        required int curFpHi,
        required int curFpLo,
        required bool isEmpty,
        required int minX,
        required int minY,
        required int maxX,
        required int maxY,
      }) {
        if (isEmpty) return firstEmptyUnique;
        if (curFpHi == 0 && curFpLo == 0) return -1;
        for (var u = 0; u < uniqueCount; u++) {
          if (uniqueEmpty[u] ||
              uniqueFpHi[u] != curFpHi ||
              uniqueFpLo[u] != curFpLo ||
              uniqueMinX[u] != minX ||
              uniqueMinY[u] != minY ||
              uniqueMaxX[u] != maxX ||
              uniqueMaxY[u] != maxY) {
            continue;
          }
          final prevOff = uniqueSlotPxOffsets[u];
          final work = workingU32();
          if (pixelsEqualU32(
            work,
            prevOff,
            work,
            curSlotPxOffset,
            singleFramePx,
          )) {
            return u;
          }
        }
        return -1;
      }

      int acceptSlot({
        required int curSlotPxOffset,
        required int curFpHi,
        required int curFpLo,
        required bool isEmpty,
        required int minX,
        required int minY,
        required int maxX,
        required int maxY,
      }) {
        final dup = findMatchingUniqueSlot(
          curSlotPxOffset: curSlotPxOffset,
          curFpHi: curFpHi,
          curFpLo: curFpLo,
          isEmpty: isEmpty,
          minX: minX,
          minY: minY,
          maxX: maxX,
          maxY: maxY,
        );
        if (dup >= 0) return dup;
        final u = uniqueCount++;
        uniqueSlotPxOffsets[u] = curSlotPxOffset;
        uniqueFpHi[u] = curFpHi;
        uniqueFpLo[u] = curFpLo;
        uniqueEmpty[u] = isEmpty;
        uniqueMinX[u] = minX;
        uniqueMinY[u] = minY;
        uniqueMaxX[u] = maxX;
        uniqueMaxY[u] = maxY;
        if (isEmpty) {
          if (firstEmptyUnique < 0) firstEmptyUnique = u;
        } else {
          hasNonEmpty = true;
          if (minX < unionMinX) unionMinX = minX;
          if (minY < unionMinY) unionMinY = minY;
          if (maxX > unionMaxX) unionMaxX = maxX;
          if (maxY > unionMaxY) unionMaxY = maxY;
        }
        return u;
      }

      RasterScene? scene;
      Map<int, int>? uniqueBySrcIdx;
      Map<int, int>? uniqueByCanonIdx;
      touchSceneEntry(contentKey, entryKey, totalFrames, poster: poster);

      store.beginDiskBatch();
      try {
        for (var j = 0; j < stripCount; j++) {
          if (cancelSlot >= 0 &&
              nativeCancelSlotLoad(cancelSlot) != cancelToken) {
            endpoint.send((
              repStripCancelled,
              requestId: reqId,
              workerRamBytes: store.ramBytes,
            ));
            recordPixelUse(fullPxCount);
            return;
          }
          final srcIdx = resolveWorkerSourceIndex(
            stripStart + j,
            totalFrames,
            frameStep,
          );
          final priorSrcUnique = uniqueBySrcIdx?[srcIdx];
          if (priorSrcUnique != null) {
            slotMap[j] = priorSrcUnique;
            compressedHitCount++;
            continue;
          }

          final candidateSlotY = uniqueCount * (height + padY);
          final slotPxOffset = candidateSlotY * width;

          final cacheHit = store.tryReadFrameU32(
            entryKey: entryKey,
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: poster,
            frameIndex: srcIdx,
            dstPixels: workingU32(),
            dstBaseOffset: slotPxOffset,
          );

          if (cacheHit) {
            compressedHitCount++;
            final u = acceptSlot(
              curSlotPxOffset: slotPxOffset,
              curFpHi: store.lastFrameFpHi,
              curFpLo: store.lastFrameFpLo,
              isEmpty: store.lastFrameIsEmpty,
              minX: store.lastFrameMinX,
              minY: store.lastFrameMinY,
              maxX: store.lastFrameMaxX,
              maxY: store.lastFrameMaxY,
            );
            slotMap[j] = u;
            (uniqueBySrcIdx ??= <int, int>{})[srcIdx] = u;
            continue;
          }

          scene ??= scenes.remove(contentKey);
          if (scene == null) {
            reportMissing(reqId, contentKey);
            return;
          }
          scenes[contentKey] = scene;

          final useCanon =
              !poster &&
              totalFrames > 1 &&
              startFrame == scene.start &&
              srcIdx >= 0 &&
              srcIdx < totalFrames;
          final canonIdx = useCanon
              ? scene.canonicalSourceFrame(srcIdx, totalFrames)
              : srcIdx;

          if (canonIdx != srcIdx) {
            void recordAliasResult(
              int fallbackPxOffset,
              ({bool isEmpty, int minX, int minY, int maxX, int maxY}) bbox,
            ) {
              final aliased = store.aliasFrame(
                entryKey: entryKey,
                width: width,
                height: height,
                totalFrames: totalFrames,
                poster: poster,
                fromFrameIndex: canonIdx,
                toFrameIndex: srcIdx,
              );
              if (aliased.aliased) {
                if (aliased.entryDiskBytes > latestDiskBytes) {
                  latestDiskBytes = aliased.entryDiskBytes;
                }
                compressedHitCount++;
              } else {
                final storedAlias = store.storeFrameU32(
                  entryKey: entryKey,
                  width: width,
                  height: height,
                  totalFrames: totalFrames,
                  poster: poster,
                  frameIndex: srcIdx,
                  srcPixels: workingU32(),
                  srcBaseOffset: fallbackPxOffset,
                  scratch: lz4,
                  bbox: bbox,
                );
                if (storedAlias.entryDiskBytes > latestDiskBytes) {
                  latestDiskBytes = storedAlias.entryDiskBytes;
                }
                compressedHitCount++;
              }
            }

            final priorCanonUnique =
                uniqueByCanonIdx?[canonIdx] ?? uniqueBySrcIdx?[canonIdx];
            if (priorCanonUnique != null) {
              final prevOff = uniqueSlotPxOffsets[priorCanonUnique];
              recordAliasResult(prevOff, (
                isEmpty: uniqueEmpty[priorCanonUnique],
                minX: uniqueMinX[priorCanonUnique],
                minY: uniqueMinY[priorCanonUnique],
                maxX: uniqueMaxX[priorCanonUnique],
                maxY: uniqueMaxY[priorCanonUnique],
              ));
              slotMap[j] = priorCanonUnique;
              (uniqueBySrcIdx ??= <int, int>{})[srcIdx] = priorCanonUnique;
              continue;
            }
            if (store.tryReadFrameU32(
              entryKey: entryKey,
              width: width,
              height: height,
              totalFrames: totalFrames,
              poster: poster,
              frameIndex: canonIdx,
              dstPixels: workingU32(),
              dstBaseOffset: slotPxOffset,
            )) {
              final fpHi = store.lastFrameFpHi;
              final fpLo = store.lastFrameFpLo;
              final bbox = (
                isEmpty: store.lastFrameIsEmpty,
                minX: store.lastFrameMinX,
                minY: store.lastFrameMinY,
                maxX: store.lastFrameMaxX,
                maxY: store.lastFrameMaxY,
              );
              recordAliasResult(slotPxOffset, bbox);
              final u = acceptSlot(
                curSlotPxOffset: slotPxOffset,
                curFpHi: fpHi,
                curFpLo: fpLo,
                isEmpty: bbox.isEmpty,
                minX: bbox.minX,
                minY: bbox.minY,
                maxX: bbox.maxX,
                maxY: bbox.maxY,
              );
              slotMap[j] = u;
              (uniqueBySrcIdx ??= <int, int>{})[srcIdx] = u;
              (uniqueByCanonIdx ??= <int, int>{})[canonIdx] = u;
              continue;
            }
          }

          final scnFrame = startFrame + canonIdx;
          final renderTarget = _isWasm
              ? ensureWasmSlotPixels(singleFramePx)
              : pixels.slice(slotPxOffset, singleFramePx);
          final startedMicros = fastlottieTelemetryEnabled
              ? telemetryClock!.elapsedMicroseconds
              : 0;
          final beforeNative = fastlottieTelemetryEnabled
              ? readNativeKernelTelemetry()
              : const (calls: 0, copiedBytes: 0);
          final beforeGeometryCalls = fastlottieTelemetryEnabled
              ? nativeGeometryKernelCalls
              : 0;
          renderSceneSoftware(scene, scnFrame, renderTarget, width, height, ws);
          if (fastlottieTelemetryEnabled) {
            final telemetry = frameTelemetry(
              startedMicros,
              beforeNative,
              beforeGeometryCalls,
            );
            renderMicros += telemetry.$1;
            kernelCalls += telemetry.$2;
            geometryCopyBytes += telemetry.$3;
          }
          vectorRenderedCount++;

          final bbox = findNonZeroBboxU32(
            renderTarget.typedList,
            width,
            height,
          );
          if (_isWasm) {
            wasmStripU32.setRange(
              slotPxOffset,
              slotPxOffset + singleFramePx,
              renderTarget.typedList,
            );
          }
          final stored = store.storeFrameU32(
            entryKey: entryKey,
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: poster,
            frameIndex: canonIdx,
            srcPixels: _isWasm ? renderTarget.typedList : workingU32(),
            srcBaseOffset: _isWasm ? 0 : slotPxOffset,
            scratch: lz4,
            bbox: bbox,
          );
          if (stored.entryDiskBytes > latestDiskBytes) {
            latestDiskBytes = stored.entryDiskBytes;
          }
          if (canonIdx != srcIdx) {
            final aliased = store.aliasFrame(
              entryKey: entryKey,
              width: width,
              height: height,
              totalFrames: totalFrames,
              poster: poster,
              fromFrameIndex: canonIdx,
              toFrameIndex: srcIdx,
            );
            if (aliased.entryDiskBytes > latestDiskBytes) {
              latestDiskBytes = aliased.entryDiskBytes;
            }
          }
          final u = acceptSlot(
            curSlotPxOffset: slotPxOffset,
            curFpHi: stored.fpHi,
            curFpLo: stored.fpLo,
            isEmpty: bbox.isEmpty,
            minX: bbox.minX,
            minY: bbox.minY,
            maxX: bbox.maxX,
            maxY: bbox.maxY,
          );
          slotMap[j] = u;
          (uniqueBySrcIdx ??= <int, int>{})[srcIdx] = u;
          if (useCanon) {
            (uniqueByCanonIdx ??= <int, int>{})[canonIdx] = u;
          }
        }
      } finally {
        store.endDiskBatch();
      }

      // Completely transparent strip -> zero-texture empty sentinel.
      if (!hasNonEmpty) {
        endpoint.send((
          repStripReady,
          requestId: reqId,
          entryKey: entryKey,
          stripStart: stripStart,
          stripCount: stripCount,
          pixels: Uint8List(0),
          vectorCount: vectorRenderedCount,
          compressedCount: compressedHitCount,
          entryDiskBytes: latestDiskBytes,
          workerRamBytes: store.ramBytes,
          stripWidth: 0,
          stripHeight: 0,
          renderMicros: renderMicros,
          kernelCalls: kernelCalls,
          geometryCopyBytes: geometryCopyBytes,
          transferBytes: 0,
          fpHi: 0,
          fpLo: 0,
          cropX: 0,
          cropY: 0,
          cropW: 0,
          cropH: 0,
          uniqueCount: 0,
          slotMap: null,
        ));
        recordPixelUse(fullPxCount);
        releaseSceneIfCached(contentKey, entryKey, totalFrames, poster: poster);
        return;
      }

      final (x: cropX, y: cropY, width: cropW, height: cropH) = _stripCrop(
        width,
        height,
        unionMinX,
        unionMinY,
        unionMaxX,
        unionMaxY,
      );
      final outPadY = uniqueCount > 1 ? 1 : 0;
      final outStripHeight = uniqueCount * cropH + (uniqueCount - 1) * outPadY;
      final outPxCount = cropW * outStripHeight;
      final outByteCount = outPxCount << 2;

      // Unique slots are assigned in first-appearance order.
      final outSlotMap = uniqueCount == stripCount ? null : slotMap;

      final fullFrameZeroCopy =
          cropX == 0 &&
          cropY == 0 &&
          cropW == width &&
          cropH == height &&
          uniqueCount == stripCount;

      final finalWork = workingU32();
      final Object packed;
      if (fullFrameZeroCopy) {
        if (outPadY > 0) {
          for (var u = 1; u < uniqueCount; u++) {
            final padStart = (u * (height + outPadY) - 1) * width;
            Rle32Codec.zeroFillU32(finalWork, padStart, width);
          }
        }
        if (_isWasm) {
          final outBytes = Uint8List(outByteCount);
          _unpackU32ToU8(finalWork, outPxCount, outBytes);
          packed = outBytes;
        } else {
          packed = packBytesForIsolate(pixelBytes(outPxCount));
        }
      } else {
        final outU32 = croppedOutput(outPxCount);
        for (var u = 0; u < uniqueCount; u++) {
          final dstOffset = u * (cropH + outPadY) * cropW;
          copyCroppedU32(
            finalWork,
            uniqueSlotPxOffsets[u],
            width,
            outU32,
            dstOffset,
            cropW,
            cropX,
            cropY,
            cropW,
            cropH,
          );
          if (!_isBrowserWorker && outPadY > 0 && u + 1 < uniqueCount) {
            final padStart = dstOffset + cropH * cropW;
            Rle32Codec.zeroFillU32(outU32, padStart, cropW);
          }
        }
        if (_isWasm) {
          final outBytes = Uint8List(outByteCount);
          _unpackU32ToU8(outU32, outPxCount, outBytes);
          packed = outBytes;
        } else {
          packed = packCroppedOutput(outU32, outPxCount);
        }
      }

      var hasStripFp = store.computeFingerprints;
      var stripFpHi = 0x9E3779B9;
      var stripFpLo = 0x85EBCA6B;
      if (hasStripFp) {
        for (var u = 0; u < uniqueCount; u++) {
          final sHi = uniqueFpHi[u];
          final sLo = uniqueFpLo[u];
          if (sHi == 0 && sLo == 0) {
            hasStripFp = false;
            break;
          }
          (stripFpHi, stripFpLo) = BitstreamStore.mixStripFingerprint(
            stripFpHi,
            stripFpLo,
            sHi,
            sLo,
          );
        }
      }
      final int fpHi;
      final int fpLo;
      if (!hasStripFp) {
        fpHi = 0;
        fpLo = 0;
      } else {
        (stripFpHi, stripFpLo) = BitstreamStore.mixStripFingerprint(
          stripFpHi,
          stripFpLo,
          (cropX & 0xFFFF) | ((cropY & 0xFFFF) << 16),
          (cropW & 0xFFFF) | ((cropH & 0xFFFF) << 16),
        );
        (fpHi, fpLo) = BitstreamStore.finalizeStripFingerprint(
          stripFpHi,
          stripFpLo,
          uniqueCount,
        );
      }
      endpoint.send((
        repStripReady,
        requestId: reqId,
        entryKey: entryKey,
        stripStart: stripStart,
        stripCount: stripCount,
        pixels: packed,
        vectorCount: vectorRenderedCount,
        compressedCount: compressedHitCount,
        entryDiskBytes: latestDiskBytes,
        workerRamBytes: store.ramBytes,
        stripWidth: cropW,
        stripHeight: outStripHeight,
        renderMicros: renderMicros,
        kernelCalls: kernelCalls,
        geometryCopyBytes: geometryCopyBytes,
        transferBytes: outByteCount,
        fpHi: fpHi,
        fpLo: fpLo,
        cropX: cropX,
        cropY: cropY,
        cropW: cropW,
        cropH: cropH,
        uniqueCount: uniqueCount,
        slotMap: outSlotMap,
      ));
      recordPixelUse(fullPxCount);
      releaseSceneIfCached(contentKey, entryKey, totalFrames, poster: poster);
    } catch (error) {
      endpoint.send((
        repFrameError,
        requestId: reqId,
        message: error.toString(),
      ));
    }
  }

  endpoint.messages.listen((Object? raw) {
    switch (raw) {
      case null:
        store.dispose();
        scenes.clear();
        sceneEntries.clear();
        sceneTouchCounts.clear();
        ws.dispose();
        pixels.dispose();
        croppedU32 = Uint32List(0);
        wasmSlotPixels?.dispose();
        wasmSlotPixels = null;
        endpoint.close();
        return;
      case (
        opConfigure,
        diskDirectory: final String? diskDir,
        maximumDiskBytes: final int diskLimit,
        maximumRamBytes: final int ramLimit,
        deduplicateUploads: final bool deduplicateUploads,
      ):
        store.maximumRamBytes = ramLimit;
        store.maximumDiskBytes = diskLimit;
        store.computeFingerprints = deduplicateUploads;
        store.setDiskDirectory(diskDir);
      case (opConfigureShared, sharedCacheId: final int id):
        sharedCacheId = id;
      case (
        opRegisterScene,
        contentKey: final String contentKey,
        scene: final RasterScene scene,
      ):
        register(contentKey, scene);
      case (
        opRegisterScene,
        contentKey: final String contentKey,
        bytes: final Uint8List bytes,
        sourceId: final int id,
        theme: final String? theme,
        options: final FastLottieOptions options,
      ):
        // A dropped template is recovered by the existing missing-scene retry.
        final reuse = bytes.isEmpty && sourceId == id ? template : null;
        if (reuse == null && bytes.isEmpty) {
          failedScenes.remove(contentKey);
          return;
        }
        try {
          final scene = RasterScene.forWorker(bytes, options, theme, reuse);
          if (reuse == null) {
            sourceId = id;
            template = scene;
          }
          register(contentKey, scene);
        } catch (error) {
          if (failedScenes.length >= maxWorkerScenes) {
            failedScenes.remove(failedScenes.keys.first);
          }
          failedScenes[contentKey] = error.toString();
        }
      case (
        opRegisterScene,
        contentKey: final String contentKey,
        bytes: final Uint8List bytes,
        options: final FastLottieOptions options,
      ):
        try {
          final Uint8List utf8Json;
          if (_isBrowserWorker) {
            if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
              throw const FormatException(
                'Compressed scene payload must be decoded before worker registration',
              );
            }
            utf8Json = bytes;
          } else {
            utf8Json = decodeLottieBytes(
              bytes,
              animationId: options.animationId,
              themeId: options.style.themeId,
            );
          }
          register(
            contentKey,
            RasterScene.compileBytes(utf8Json, options, collectWarnings: false),
          );
        } catch (error) {
          if (failedScenes.length >= maxWorkerScenes) {
            failedScenes.remove(failedScenes.keys.first);
          }
          failedScenes[contentKey] = error.toString();
        }
      case (
        opRenderFrame,
        requestId: final int reqId,
        entryKey: final String entryKey,
        contentKey: final String contentKey,
        frame: final double frame,
        frameIndex: final int frameIndex,
        width: final int width,
        height: final int height,
        totalFrames: final int totalFrames,
        poster: final bool poster,
      ):
        try {
          touchSceneEntry(contentKey, entryKey, totalFrames, poster: poster);
          final pxCount = width * height;
          final frameByteLen = pxCount << 2;
          final Uint8List dstBytes;
          if (_isWasm) {
            dstBytes = ensureWasmFrameBytes(frameByteLen);
          } else {
            ensurePixels(pxCount);
            dstBytes = pixelBytes(pxCount);
          }

          final cacheHit = store.tryReadFrame(
            entryKey: entryKey,
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: poster,
            frameIndex: frameIndex,
            dstBgra: dstBytes,
          );

          void sendReady({
            required Uint8List bytes,
            required bool vectorRendered,
            required int entryDiskBytes,
            required int renderMicros,
            required int kernelCalls,
            required int geometryCopyBytes,
            required int fpHi,
            required int fpLo,
          }) {
            final packed = _isWasm
                ? (Uint8List(frameByteLen)..setRange(0, frameByteLen, bytes))
                : packBytesForIsolate(bytes);
            endpoint.send((
              repFrameReady,
              requestId: reqId,
              entryKey: entryKey,
              pixels: packed,
              vectorRendered: vectorRendered,
              entryDiskBytes: entryDiskBytes,
              workerRamBytes: store.ramBytes,
              renderMicros: renderMicros,
              kernelCalls: kernelCalls,
              geometryCopyBytes: geometryCopyBytes,
              transferBytes: frameByteLen,
              fpHi: fpHi,
              fpLo: fpLo,
            ));
            recordPixelUse(pxCount);
            releaseSceneIfCached(
              contentKey,
              entryKey,
              totalFrames,
              poster: poster,
            );
          }

          if (cacheHit) {
            sendReady(
              bytes: dstBytes,
              vectorRendered: false,
              entryDiskBytes: -1,
              renderMicros: 0,
              kernelCalls: 0,
              geometryCopyBytes: 0,
              fpHi: store.lastFrameFpHi,
              fpLo: store.lastFrameFpLo,
            );
            return;
          }

          final scene = scenes.remove(contentKey);
          if (scene == null) {
            reportMissing(reqId, contentKey);
            return;
          }
          scenes[contentKey] = scene;

          final useCanon =
              !poster &&
              totalFrames > 1 &&
              scene.hasCanonicalSourceFrames &&
              frame == scene.start + frameIndex &&
              frameIndex >= 0 &&
              frameIndex < totalFrames;
          final canonIdx = useCanon
              ? scene.canonicalSourceFrame(frameIndex, totalFrames)
              : frameIndex;

          if (canonIdx != frameIndex &&
              store.tryReadFrame(
                entryKey: entryKey,
                width: width,
                height: height,
                totalFrames: totalFrames,
                poster: poster,
                frameIndex: canonIdx,
                dstBgra: dstBytes,
              )) {
            final aliased = store.aliasFrame(
              entryKey: entryKey,
              width: width,
              height: height,
              totalFrames: totalFrames,
              poster: poster,
              fromFrameIndex: canonIdx,
              toFrameIndex: frameIndex,
            );
            final fpHi = aliased.aliased ? aliased.fpHi : store.lastFrameFpHi;
            final fpLo = aliased.aliased ? aliased.fpLo : store.lastFrameFpLo;
            sendReady(
              bytes: dstBytes,
              vectorRendered: false,
              entryDiskBytes: aliased.entryDiskBytes > 0
                  ? aliased.entryDiskBytes
                  : -1,
              renderMicros: 0,
              kernelCalls: 0,
              geometryCopyBytes: 0,
              fpHi: fpHi,
              fpLo: fpLo,
            );
            return;
          }

          if (_isWasm) ensurePixels(pxCount);
          final renderFrame = canonIdx != frameIndex
              ? scene.start + canonIdx
              : frame;
          final startedMicros = fastlottieTelemetryEnabled
              ? telemetryClock!.elapsedMicroseconds
              : 0;
          final beforeNative = fastlottieTelemetryEnabled
              ? readNativeKernelTelemetry()
              : const (calls: 0, copiedBytes: 0);
          final beforeGeometryCalls = fastlottieTelemetryEnabled
              ? nativeGeometryKernelCalls
              : 0;
          renderSceneSoftware(scene, renderFrame, pixels, width, height, ws);
          final telemetry = fastlottieTelemetryEnabled
              ? frameTelemetry(startedMicros, beforeNative, beforeGeometryCalls)
              : const (0, 0, 0);
          final stored = store.storeFrameU32(
            entryKey: entryKey,
            width: width,
            height: height,
            totalFrames: totalFrames,
            poster: poster,
            frameIndex: canonIdx,
            srcPixels: pixels.typedList,
            scratch: lz4,
          );
          var entryDiskBytes = stored.entryDiskBytes;
          if (canonIdx != frameIndex) {
            final aliased = store.aliasFrame(
              entryKey: entryKey,
              width: width,
              height: height,
              totalFrames: totalFrames,
              poster: poster,
              fromFrameIndex: canonIdx,
              toFrameIndex: frameIndex,
            );
            if (aliased.entryDiskBytes > entryDiskBytes) {
              entryDiskBytes = aliased.entryDiskBytes;
            }
          }
          final Uint8List renderedBytes;
          if (_isWasm) {
            _unpackU32ToU8(pixels.typedList, pxCount, dstBytes);
            renderedBytes = dstBytes;
          } else {
            renderedBytes = pixelBytes(pxCount);
          }
          sendReady(
            bytes: renderedBytes,
            vectorRendered: true,
            entryDiskBytes: entryDiskBytes,
            renderMicros: telemetry.$1,
            kernelCalls: telemetry.$2,
            geometryCopyBytes: telemetry.$3,
            fpHi: stored.fpHi,
            fpLo: stored.fpLo,
          );
        } catch (error) {
          endpoint.send((
            repFrameError,
            requestId: reqId,
            message: error.toString(),
          ));
        }
      case (
        opRenderStrip,
        requestId: final int reqId,
        entryKey: final String entryKey,
        contentKey: final String contentKey,
        stripStart: final int stripStart,
        stripCount: final int stripCount,
        startFrame: final double startFrame,
        frameStep: final double frameStep,
        width: final int width,
        height: final int height,
        totalFrames: final int totalFrames,
        poster: final bool poster,
      ):
        renderStripJob(
          reqId: reqId,
          entryKey: entryKey,
          contentKey: contentKey,
          stripStart: stripStart,
          stripCount: stripCount,
          startFrame: startFrame,
          frameStep: frameStep,
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: poster,
          cancelSlot: -1,
          cancelToken: 0,
        );
      case (
        opRenderStripNative,
        requestId: final int reqId,
        entryKey: final String entryKey,
        contentKey: final String contentKey,
        stripStart: final int stripStart,
        stripCount: final int stripCount,
        startFrame: final double startFrame,
        frameStep: final double frameStep,
        width: final int width,
        height: final int height,
        totalFrames: final int totalFrames,
        poster: final bool poster,
        cancelSlot: final int cancelSlot,
        cancelToken: final int cancelToken,
      ):
        renderStripJob(
          reqId: reqId,
          entryKey: entryKey,
          contentKey: contentKey,
          stripStart: stripStart,
          stripCount: stripCount,
          startFrame: startFrame,
          frameStep: frameStep,
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: poster,
          cancelSlot: cancelSlot,
          cancelToken: cancelToken,
        );
      case (
        opRenderSurface,
        requestId: final int reqId,
        entryKey: final String entryKey,
        contentKey: final String contentKey,
        frameIndex: final int frameIndex,
        startFrame: final double startFrame,
        frameStep: final double frameStep,
        width: final int width,
        height: final int height,
        totalFrames: final int totalFrames,
        poster: final bool poster,
        surfaceHandle: final int surfaceHandle,
      ):
        renderSurfaceJob(
          reqId: reqId,
          entryKey: entryKey,
          contentKey: contentKey,
          frameIndex: frameIndex,
          startFrame: startFrame,
          frameStep: frameStep,
          width: width,
          height: height,
          totalFrames: totalFrames,
          poster: poster,
          surfaceHandle: surfaceHandle,
        );
      case (opDeleteDisk, entryKey: final String entryKey):
        store.deleteDiskEntry(entryKey);
        store.evictEntryRam(entryKey);
        for (final entries in sceneEntries.values) {
          entries.remove(entryKey);
        }
        endpoint.send((
          repDeleted,
          entryKey: entryKey,
          workerRamBytes: store.ramBytes,
        ));
      case (opClearMem,):
        sourceId = null;
        template = null;
        store.clearRam();
        store.closeOpenFiles();
        store.shrinkScratch();
        scenes.clear();
        sceneEntries.clear();
        sceneTouchCounts.clear();
        failedScenes.clear();
        ws.resetCaches();
        ws.trimScratch(aggressive: true);
        lz4.shrinkScratch();
        smallPixelStreak = 0;
        if (pixels.typedList.length > defaultPixelCap) {
          pixels.reallocate(defaultPixelCap, 0);
        }
        croppedU32 = Uint32List(0);
        if (_isWasm) {
          wasmFrameBytes = Uint8List(0);
          wasmStripU32 = Uint32List(0);
          wasmSlotPixels?.dispose();
          wasmSlotPixels = null;
        }
        endpoint.send((
          repDeleted,
          entryKey: '',
          workerRamBytes: store.ramBytes,
        ));
    }
  });
}
