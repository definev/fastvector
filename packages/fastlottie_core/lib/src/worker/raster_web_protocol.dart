import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import '../scene/options.dart';
import 'worker_messages.dart';

const webWorkerAsset = 'packages/fastlottie/lib/src/wasm/fastlottie_worker.js';
const workerInit = -1;
const workerReady = -2;
const workerFailed = -3;
// A separate wire opcode lets older worker assets reject lenient requests
// explicitly, triggering the host's inline fallback.
const _registerLenientScene = 7;
// Older workers fail this opcode and trigger inline fallback. Never let
// them cache an unthemed frame under the key of a themed scene.
const _registerVectorScene = 8;
// Theme properties travel independently of the reusable animation JSON.
const _registerStyledScene = 9;

// The wire format carries only numbers, strings, and transferable byte buffers.
// The Dart records stay private to the scheduler and raster worker.
(JSArray<JSAny?>, JSArray<JSAny?>) encodeWorkerMessage(List<Object?> values) {
  final transfer = <JSAny?>[];
  final message = [
    for (final value in values)
      switch (value) {
        final Uint8List bytes => _transferBytes(bytes, transfer),
        final int n => n.toJS,
        final double n => n.toJS,
        final String s => s.toJS,
        final bool b => b.toJS,
        null => null,
        _ => throw ArgumentError('Unsupported raster worker field'),
      },
  ];
  return (message.toJS, transfer.toJS);
}

const bool _isWasmProtocol = bool.fromEnvironment('dart.tool.dart2wasm');

JSUint8Array _transferBytes(Uint8List bytes, List<JSAny?> transfer) {
  // Output is already a private copy of the raster heap. Scene registration
  // passes a private copy too on dart2js, where transfer detaches the buffer;
  // dart2wasm `.toJS` already copies out of the WasmGC heap.
  final array = bytes.toJS;
  transfer.add(array.getProperty<JSArrayBuffer>('buffer'.toJS));
  return array;
}

(JSArray<JSAny?>, JSArray<JSAny?>) encodeRequest(Object? request) =>
    encodeWorkerMessage(switch (request) {
      (
        opConfigure,
        diskDirectory: final String? dir,
        maximumDiskBytes: int _,
        maximumRamBytes: final int limit,
        deduplicateUploads: final bool deduplicateUploads,
      ) =>
        [opConfigure, dir, limit, deduplicateUploads],
      (
        opRegisterScene,
        contentKey: final String key,
        bytes: final Uint8List bytes,
        sourceId: final int? sourceId,
        theme: final String? theme,
        options: final FastLottieOptions options,
      ) =>
        [
          sourceId != null
              ? _registerStyledScene
              : options.compliance == FastLottieCompliance.lenient
              ? _registerLenientScene
              : opRegisterScene,
          key,
          _isWasmProtocol ? bytes : Uint8List.fromList(bytes),
          options.useSimd,
          if (sourceId != null) ...[
            options.compliance == FastLottieCompliance.lenient,
            options.style.values.isEmpty
                ? null
                : jsonEncode(options.style.toWire()),
            sourceId,
            theme,
            options.needsIndex,
          ],
        ],
      (
        opRenderFrame,
        requestId: final int id,
        entryKey: final String entry,
        contentKey: final String scene,
        frame: final double frame,
        frameIndex: final int index,
        width: final int width,
        height: final int height,
        totalFrames: final int total,
        poster: final bool poster,
      ) =>
        [
          opRenderFrame,
          id,
          entry,
          scene,
          frame,
          index,
          width,
          height,
          total,
          poster,
        ],
      (
        opRenderStrip,
        requestId: final int id,
        entryKey: final String entry,
        contentKey: final String scene,
        stripStart: final int start,
        stripCount: final int count,
        startFrame: final double frame,
        frameStep: final double step,
        width: final int width,
        height: final int height,
        totalFrames: final int total,
        poster: final bool poster,
      ) =>
        [
          opRenderStrip,
          id,
          entry,
          scene,
          start,
          count,
          frame,
          step,
          width,
          height,
          total,
          poster,
        ],
      (opClearMem,) => [opClearMem],
      _ => throw ArgumentError('Unsupported raster worker request'),
    });

(JSArray<JSAny?>, JSArray<JSAny?>) encodeReply(
  Object? reply,
) => encodeWorkerMessage(switch (reply) {
  (
    repFrameReady,
    requestId: final int id,
    entryKey: final String entry,
    pixels: final Uint8List bytes,
    vectorRendered: final bool rendered,
    entryDiskBytes: final int disk,
    workerRamBytes: final int ram,
    renderMicros: final int renderMicros,
    kernelCalls: final int kernelCalls,
    geometryCopyBytes: final int geometryCopyBytes,
    transferBytes: final int transferBytes,
    fpHi: final int fpHi,
    fpLo: final int fpLo,
  ) =>
    [
      repFrameReady,
      id,
      entry,
      bytes,
      rendered,
      disk,
      ram,
      renderMicros,
      kernelCalls,
      geometryCopyBytes,
      transferBytes,
      fpHi,
      fpLo,
    ],
  (
    repStripReady,
    requestId: final int id,
    entryKey: final String entry,
    stripStart: final int start,
    stripCount: final int count,
    pixels: final Uint8List bytes,
    vectorCount: final int rendered,
    compressedCount: final int hits,
    entryDiskBytes: final int disk,
    workerRamBytes: final int ram,
    stripWidth: final int width,
    stripHeight: final int height,
    renderMicros: final int renderMicros,
    kernelCalls: final int kernelCalls,
    geometryCopyBytes: final int geometryCopyBytes,
    transferBytes: final int transferBytes,
    fpHi: final int fpHi,
    fpLo: final int fpLo,
    cropX: final int cropX,
    cropY: final int cropY,
    cropW: final int cropW,
    cropH: final int cropH,
    uniqueCount: final int uniqueCount,
    slotMap: final Uint8List? slotMap,
  ) =>
    [
      repStripReady,
      id,
      entry,
      start,
      count,
      bytes,
      rendered,
      hits,
      disk,
      ram,
      width,
      height,
      renderMicros,
      kernelCalls,
      geometryCopyBytes,
      transferBytes,
      fpHi,
      fpLo,
      cropX,
      cropY,
      cropW,
      cropH,
      uniqueCount,
      slotMap,
    ],
  (repFrameError, requestId: final int id, message: final String error) => [
    repFrameError,
    id,
    error,
  ],
  (repSceneMissing, requestId: final int id, contentKey: final String key) => [
    repSceneMissing,
    id,
    key,
  ],
  (repDeleted, entryKey: final String entry, workerRamBytes: final int ram) => [
    repDeleted,
    entry,
    ram,
  ],
  _ => throw ArgumentError('Unsupported raster worker reply'),
});

final class WorkerMessage {
  WorkerMessage(JSAny? data) : _fields = (data as JSArray<JSAny?>).toDart;
  final List<JSAny?> _fields;
  int i(int index) => (_fields[index] as JSNumber).toDartInt;
  double d(int index) => (_fields[index] as JSNumber).toDartDouble;
  String s(int index) => (_fields[index] as JSString).toDart;
  bool b(int index) => (_fields[index] as JSBoolean).toDart;
  Uint8List bytes(int index) => (_fields[index] as JSUint8Array).toDart;
  int get op => i(0);
  bool get isSceneRegistration =>
      op == opRegisterScene ||
      op == _registerLenientScene ||
      op == _registerVectorScene ||
      op == _registerStyledScene;

  Object decodeRequest({Uint8List? sceneBytes}) => switch (op) {
    _registerStyledScene => (
      opRegisterScene,
      contentKey: s(1),
      bytes: sceneBytes ?? bytes(2),
      sourceId: i(6),
      theme: _fields[7] == null ? null : s(7),
      options: FastLottieOptions(
        useSimd: b(3),
        indexProperties: _fields.length > 8 && b(8),
        style: _fields[5] == null
            ? FastLottieStyle.empty
            : FastLottieStyle.fromWire(jsonDecode(s(5)) as List),
        compliance: b(4)
            ? FastLottieCompliance.lenient
            : FastLottieCompliance.strict,
      ),
    ),
    opConfigure => (
      opConfigure,
      diskDirectory: _fields[1] == null ? null : s(1),
      maximumDiskBytes: 0,
      maximumRamBytes: i(2),
      deduplicateUploads: b(3),
    ),
    opRegisterScene || _registerLenientScene || _registerVectorScene => (
      opRegisterScene,
      contentKey: s(1),
      bytes: sceneBytes ?? bytes(2),
      options: FastLottieOptions(
        useSimd: b(3),
        style: op == _registerVectorScene && _fields.length > 5
            ? FastLottieStyle(
                values: [
                  for (final e
                      in (jsonDecode(s(5)) as Map).cast<String, int>().entries)
                    LottieTarget.slot(e.key).rgb(e.value),
                ],
              )
            : FastLottieStyle.empty,
        compliance:
            op == _registerLenientScene || (op == _registerVectorScene && b(4))
            ? FastLottieCompliance.lenient
            : FastLottieCompliance.strict,
      ),
    ),
    opRenderFrame => (
      opRenderFrame,
      requestId: i(1),
      entryKey: s(2),
      contentKey: s(3),
      frame: d(4),
      frameIndex: i(5),
      width: i(6),
      height: i(7),
      totalFrames: i(8),
      poster: b(9),
    ),
    opRenderStrip => (
      opRenderStrip,
      requestId: i(1),
      entryKey: s(2),
      contentKey: s(3),
      stripStart: i(4),
      stripCount: i(5),
      startFrame: d(6),
      frameStep: d(7),
      width: i(8),
      height: i(9),
      totalFrames: i(10),
      poster: b(11),
    ),
    opClearMem => (opClearMem,),
    _ => throw const FormatException('Invalid raster worker request'),
  };

  Object decodeReply() => switch (op) {
    repFrameReady => (
      repFrameReady,
      requestId: i(1),
      entryKey: s(2),
      pixels: bytes(3),
      vectorRendered: b(4),
      entryDiskBytes: i(5),
      workerRamBytes: i(6),
      renderMicros: i(7),
      kernelCalls: i(8),
      geometryCopyBytes: i(9),
      transferBytes: i(10),
      fpHi: i(11),
      fpLo: i(12),
    ),
    repStripReady => (
      repStripReady,
      requestId: i(1),
      entryKey: s(2),
      stripStart: i(3),
      stripCount: i(4),
      pixels: bytes(5),
      vectorCount: i(6),
      compressedCount: i(7),
      entryDiskBytes: i(8),
      workerRamBytes: i(9),
      stripWidth: i(10),
      stripHeight: i(11),
      renderMicros: i(12),
      kernelCalls: i(13),
      geometryCopyBytes: i(14),
      transferBytes: i(15),
      fpHi: i(16),
      fpLo: i(17),
      cropX: i(18),
      cropY: i(19),
      cropW: i(20),
      cropH: i(21),
      uniqueCount: i(22),
      slotMap: _fields[23] == null ? null : bytes(23),
    ),
    repFrameError => (repFrameError, requestId: i(1), message: s(2)),
    repSceneMissing => (repSceneMissing, requestId: i(1), contentKey: s(2)),
    repDeleted => (repDeleted, entryKey: s(1), workerRamBytes: i(2)),
    _ => throw const FormatException('Invalid raster worker reply'),
  };
}
