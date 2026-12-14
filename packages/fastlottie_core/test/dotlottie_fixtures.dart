import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

Uint8List bundleBytes(Map<String, Object> entries, {bool store = false}) {
  final archive = Archive();
  for (final entry in entries.entries) {
    final value = entry.value;
    final data = value is List<int> ? value : utf8.encode(jsonEncode(value));
    final file = ArchiveFile.bytes(entry.key, data);
    if (store) file.compression = CompressionType.none;
    archive.add(file);
  }
  return ZipEncoder().encodeBytes(archive);
}

Map<String, Object> animation(int width, {int type = 1}) => {
  'fr': 30,
  'ip': 0,
  'op': 30,
  'w': width,
  'h': 32,
  'layers': [
    {
      'ty': type,
      'ip': 4,
      'op': 25,
      'ks': <String, Object>{},
      'sw': 16,
      'sh': 16,
      'sc': '#00ff00',
    },
  ],
};

Uint8List twoAnimations({bool store = false}) => bundleBytes({
  'manifest.json': {
    'version': '2',
    'animations': [
      {'id': 'first'},
      {'id': 'second'},
    ],
  },
  't/red.json': {'rules': []},
  'a/second.json': animation(64),
  'a/first.json': animation(32),
}, store: store);
