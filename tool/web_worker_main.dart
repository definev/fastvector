import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:fastlottie_core/browser_worker.dart';
import 'package:fastvector/kernels.dart' show isSimdSupported;
import 'package:fastvector/wasm.dart';
import 'package:web/web.dart' as web;

@JS('self')
external web.DedicatedWorkerGlobalScope get _scope;

@JS('DecompressionStream')
extension type _DecompressionStream._(JSObject _) implements JSObject {
  external factory _DecompressionStream(String format);
}

extension type _ReadableStream._(JSObject _) implements JSObject {
  external _ReadableStream pipeThrough(_DecompressionStream transform);
  external _StreamReader getReader();
}

extension type _StreamReader._(JSObject _) implements JSObject {
  external JSPromise<_ReadChunk> read();
  external JSPromise<JSAny?> cancel();
}

extension type _ReadChunk._(JSObject _) implements JSObject {
  external bool get done;
  external JSUint8Array? get value;
}

extension type _BlobStream._(web.Blob _) implements web.Blob {
  external _ReadableStream stream();
}

Future<Uint8List> _gunzipBrowser(Uint8List gzipBytes, int maxBytes) async {
  final blob = web.Blob([gzipBytes.toJS].toJS) as _BlobStream;
  final reader = blob
      .stream()
      .pipeThrough(_DecompressionStream('gzip'))
      .getReader();
  final builder = BytesBuilder(copy: false);
  var total = 0;
  while (true) {
    final chunk = await reader.read().toDart;
    if (chunk.done) break;
    final data = chunk.value?.toDart;
    if (data == null || data.isEmpty) continue;
    total += data.length;
    if (total > maxBytes) {
      await reader.cancel().toDart;
      throw const FormatException('Lottie gzip payload exceeds decode budget');
    }
    builder.add(data);
  }
  return builder.takeBytes();
}

void main() {
  final endpoint = _Endpoint();
  var ready = false;
  var pendingOps = 0;
  var queue = Future<void>.value();

  Future<void> dispatchMessage(WorkerMessage message) async {
    try {
      if (!ready) {
        if (message.op != workerInit) {
          throw const FormatException('Incompatible FastLottie worker host');
        }
        try {
          final response = await _scope.fetch(message.s(1).toJS).toDart;
          if (response.ok) {
            await initializeWasmKernels(
              (await response.arrayBuffer().toDart).toDart.asUint8List(),
            );
          }
        } catch (_) {
          // The worker can still rasterize in Dart without the C module.
        }
        softwareWorkerEntry(endpoint);
        ready = true;
        final (data, transfer) = encodeWorkerMessage([
          workerReady,
          isSimdSupported,
        ]);
        _scope.postMessage(data, transfer);
      } else {
        Uint8List? source;
        if (message.isSceneRegistration) {
          final bytes = message.bytes(2);
          if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
            try {
              source = await _gunzipBrowser(bytes, 16 * 1024 * 1024);
            } catch (error) {
              // Surface failures through normal per-scene isolation.
              source = utf8.encode('!gzip:$error');
            }
          }
        }
        // Replace just the payload, preserving source ID, style and theme.
        endpoint.inbox.add(message.decodeRequest(sceneBytes: source));
      }
    } catch (error) {
      final (data, transfer) = encodeWorkerMessage([workerFailed, '$error']);
      _scope.postMessage(data, transfer);
    }
  }

  _scope.onmessage = ((web.MessageEvent event) {
    try {
      final message = WorkerMessage(event.data);
      final isGzipRegister =
          ready &&
          message.isSceneRegistration &&
          message.bytes(2).length >= 2 &&
          message.bytes(2)[0] == 0x1f &&
          message.bytes(2)[1] == 0x8b;
      if (!ready || pendingOps > 0 || isGzipRegister) {
        pendingOps++;
        queue = queue.then((_) async {
          try {
            await dispatchMessage(message);
          } finally {
            pendingOps--;
          }
        });
        return;
      }
      endpoint.inbox.add(message.decodeRequest());
    } catch (error) {
      final (data, transfer) = encodeWorkerMessage([workerFailed, '$error']);
      _scope.postMessage(data, transfer);
    }
  }).toJS;
}

final class _Endpoint implements WorkerEndpoint {
  final inbox = StreamController<Object?>();

  @override
  Stream<Object?> get messages => inbox.stream;

  @override
  void send(Object? reply) {
    final (message, transfer) = encodeReply(reply);
    _scope.postMessage(message, transfer);
  }

  @override
  void close() {
    unawaited(inbox.close());
    _scope.close();
  }
}
