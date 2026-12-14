// Driven by benchmark/decode.mjs. See benchmark/prepare_decode.py.
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data' show BytesBuilder;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum Method { archive, codec, filter, hybrid }

typedef Decoded = (Uint8List, Map<String, dynamic>?);
typedef Decode = Decoded Function(Uint8List, Method);

class _BoundedSink extends ByteConversionSinkBase {
  _BoundedSink(this.size);
  final int size;
  final bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > size) {
      throw const FormatException('Overflow');
    }
    bytes.add(chunk);
  }

  @override
  void close() {
    if (bytes.length != size) throw const FormatException('Incomplete');
  }
}

// Like ZLibCodec.decode, but cap output as it arrives.
Uint8List codec(Uint8List data, int size) {
  final sink = _BoundedSink(size);
  ZLibCodec(raw: true).decoder.startChunkedConversion(sink)
    ..add(data)
    ..close();
  return sink.bytes.takeBytes();
}

Uint8List filter(Uint8List data, int size) {
  final out = Uint8List(size);
  final z = RawZLibFilter.inflateFilter(raw: true);
  var written = 0;
  z.process(data, 0, data.length);
  for (final end in const [false, true]) {
    while (true) {
      final chunk = z.processed(flush: end, end: end);
      if (chunk == null) break;
      final next = written + chunk.length;
      if (next > size) throw const FormatException('Overflow');
      out.setRange(written, next, chunk);
      written = next;
    }
  }
  if (written != size) throw const FormatException('Incomplete');
  return out;
}

Future<Uint8List> _load(String file) async =>
    Uint8List.sublistView(await rootBundle.load('assets/$file'));

Uint8List _pack(List<int> json) {
  final archive = Archive()
    ..add(
      ArchiveFile.string(
        'manifest.json',
        '{"version":"2","animations":[{"id":"main"}]}',
      ),
    )
    ..add(ArchiveFile.bytes('a/main.json', json));
  return ZipEncoder().encodeBytes(
    archive,
    level: 6,
    modified: DateTime.utc(2020),
  );
}

// Give each copy its own precomps, keeping internal references valid.
Uint8List _repeat(List<int> source, int copies) {
  final doc = jsonDecode(utf8.decode(source)) as Map;
  final layers = <Map>[];
  final assets = <Map>[];
  for (var i = 0; i < copies; i++) {
    final copy = jsonDecode(
      jsonEncode(doc).replaceAll('"comp_', '"copy${i}_comp_'),
    ) as Map;
    assets.addAll((copy['assets'] as List).cast<Map>());
    for (final layer in copy['layers'] as List) {
      layer['ind'] = layers.length + 1;
      layers.add(layer as Map);
    }
  }
  doc['assets'] = assets;
  doc['layers'] = layers;
  return utf8.encode(jsonEncode(doc));
}

Future<Map<String, Uint8List>> _fixtures() async {
  final phoenix = gzip.decode(await _load('tgs/emoji_u1f426_200d_1f525.tgs'));
  final tiger = gzip.decode(await _load('tgs/emoji_u1f405.tgs'));
  return {
    'cosmos': await _load('showcase/cosmos.lottie'),
    'morph': _pack(await _load('showcase/morph.json')),
    'phoenix': _pack(phoenix),
    'tiger2': _pack(_repeat(tiger, 2)),
    'tiger3': _pack(_repeat(tiger, 3)),
    'phoenix2': _pack(_repeat(phoenix, 2)),
    'tiger4': _pack(_repeat(tiger, 4)),
    'phoenix3': _pack(_repeat(phoenix, 3)),
    'tiger5': _pack(_repeat(tiger, 5)),
    'phoenix4': _pack(_repeat(phoenix, 4)),
    'phoenix12': _pack(_repeat(phoenix, 12)),
  };
}

Decoded? _held;

// Sample from another isolate while the decoder blocks the main isolate.
void _sample(SendPort reply) {
  final commands = ReceivePort();
  var peak = ProcessInfo.currentRss;
  var readings = 0;
  final timer = Timer.periodic(const Duration(milliseconds: 1), (_) {
    peak = max(peak, ProcessInfo.currentRss);
    readings++;
  });
  reply.send(commands.sendPort);
  commands.listen((message) {
    timer.cancel();
    commands.close();
    (message as SendPort).send((peak, readings));
  });
}

Future<Map<String, Object>> _memory(
  Decode decode,
  Uint8List source,
  Method method,
  int count,
) async {
  final ready = ReceivePort();
  final done = ReceivePort();
  await Isolate.spawn(_sample, ready.sendPort);
  final port = await ready.first as SendPort;
  ready.close();
  final stats = _run(decode, source, method, 'memory', count);
  port.send(done.sendPort);
  final (peak, readings) = await done.first as (int, int);
  done.close();
  return {
    ...stats,
    'sampledPeak': max(peak, stats['rssPeak']! as int),
    'readings': readings,
  };
}

Map<String, Object> _run(
  Decode decode,
  Uint8List source,
  Method method,
  String action,
  int count,
) {
  final times = Int64List(count);
  final clock = Stopwatch();
  final start = ProcessInfo.currentRss;
  var peak = start;
  var capacity = 0;
  for (var i = 0; i < count; i++) {
    clock.reset();
    clock.start();
    final result = decode(source, method);
    clock.stop();
    times[i] = clock.elapsedMicroseconds;
    capacity = result.$1.buffer.lengthInBytes;
    if (action == 'hold') _held = result;
    if (action == 'memory') peak = max(peak, ProcessInfo.currentRss);
  }
  return {
    'capacity': capacity,
    if (action == 'time') 'us': times.toList(),
    if (action == 'memory') ...{
      'rssStart': start,
      'rssPeak': peak,
      'rssEnd': ProcessInfo.currentRss,
    },
  };
}

Future<void> runBenchmark(Decode decode) async {
  WidgetsFlutterBinding.ensureInitialized();
  final status = ValueNotifier('Preparing dotLottie files…');
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xff202e58),
        child: Center(
          child: ValueListenableBuilder(
            valueListenable: status,
            builder: (_, text, _) => Text(text, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );
  final fixtures = await _fixtures();
  final info = <String, Object>{};
  for (final entry in fixtures.entries) {
    final bytes = entry.value;
    final (json, theme) = decode(bytes, Method.archive);
    for (final method in Method.values.skip(1)) {
      final actual = decode(bytes, method);
      if (!listEquals(actual.$1, json) ||
          jsonEncode(actual.$2) != jsonEncode(theme)) {
        throw StateError('Output mismatch: ${entry.key} $method');
      }
    }
    info[entry.key] = {
      'zip': bytes.length,
      'json': json.length,
      'crc': getCrc32(json),
      'theme': theme != null,
    };
  }
  status.value = 'dotLottie decode • ready\nRun benchmark/decode.mjs';
  registerExtension('ext.fastlottie.decode', (_, args) async {
    try {
      final action = args['action']!;
      final result = switch (action) {
        'info' => {
          'profile': kProfileMode,
          'sdk': Platform.version,
          'files': info,
        },
        'clear' => {'released': _held?.$1.length ?? 0},
        'status' => {'status': status.value = args['message']!},
        'memory' => await _memory(
          decode,
          fixtures[args['file']]!,
          Method.values.byName(args['method']!),
          int.parse(args['count']!),
        ),
        _ => _run(
          decode,
          fixtures[args['file']]!,
          Method.values.byName(args['method']!),
          action,
          int.parse(args['count']!),
        ),
      };
      if (action == 'clear') _held = null;
      return ServiceExtensionResponse.result(jsonEncode(result));
    } catch (e, stack) {
      return ServiceExtensionResponse.error(
        ServiceExtensionResponse.extensionError,
        '$e\n$stack',
      );
    }
  });
}
