import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../platform/zip_inflate_stub.dart'
    if (dart.library.io) '../platform/zip_inflate_io.dart';
import '../scene/options.dart';

/// Animation choices in a dotLottie v1 or v2 bundle.
final class DotLottieManifest {
  DotLottieManifest._(
    this._directory,
    this.animationIds,
    this.defaultAnimationId,
    this.themeIds,
    this.initialThemes,
    this._scopes,
  );

  /// Reads only the ZIP directory and root manifest, without compiling a scene.
  factory DotLottieManifest.fromBytes(List<int> bytes) =>
      _Bundle(bytes).manifest;

  /// IDs in manifest order, independent of the ordering of files in the ZIP.
  final List<String> animationIds;

  /// The declared or first animation, or null for a state-machine-only start.
  final String? defaultAnimationId;

  /// Declared v2 themes in manifest order.
  final List<String> themeIds;

  /// Initial theme ID per animation, when specified.
  final Map<String, String> initialThemes;

  final String _directory;
  final Map<String, Set<String>> _scopes;

  /// Global themes and those explicitly scoped to [animationId].
  List<String> themeIdsFor(String animationId) {
    if (!animationIds.contains(animationId)) {
      throw ArgumentError.value(
        animationId,
        'animationId',
        'Unknown animation',
      );
    }
    return List.unmodifiable(themeIds.where((id) => _allows(id, animationId)));
  }

  bool _allows(String theme, String animation) =>
      _scopes[theme]?.contains(animation) ?? true;

  static DotLottieManifest _parse(Uint8List bytes) {
    final Object? manifest;
    try {
      manifest = jsonDecode(utf8.decode(bytes));
    } on FormatException catch (error) {
      throw FormatException('Invalid manifest.json: ${error.message}');
    }
    if (manifest is! Map<String, dynamic>) {
      throw const FormatException('Expected an object in manifest.json');
    }
    final version = manifest['version'];
    final directory = switch (version) {
      '1' || '1.0' => 'animations',
      '2' || '2.0' => 'a',
      _ => throw FormatException('Unsupported manifest.json version: $version'),
    };
    final animations = manifest['animations'];
    if (animations is! List || animations.isEmpty) {
      throw const FormatException(
        'Expected non-empty manifest.json animations',
      );
    }
    final themes = <String>{};
    final scopes = <String, Set<String>>{};
    final initialThemes = <String, String>{};
    if (directory == 'a' && manifest['themes'] != null) {
      final list = manifest['themes'];
      if (list is! List) {
        throw const FormatException('Invalid manifest.json themes');
      }
      for (var i = 0; i < list.length; i++) {
        final item = list[i];
        final id = item is Map ? item['id'] : null;
        if (id is! String || !_validSegment(id) || !themes.add(id)) {
          throw FormatException(
            'Invalid or duplicate manifest.json themes[$i].id',
          );
        }
      }
    }
    final ids = <String>{};
    for (var i = 0; i < animations.length; i++) {
      final animation = animations[i];
      final id = animation is Map ? animation['id'] : null;
      if (id is! String || !_validSegment(id) || !ids.add(id)) {
        throw FormatException(
          'Invalid or duplicate manifest.json animations[$i].id',
        );
      }
      if (directory == 'a' && animation['themes'] != null) {
        final scoped = animation['themes'];
        if (scoped is! List) {
          throw FormatException('Invalid manifest.json animations[$i].themes');
        }
        for (final theme in scoped) {
          if (theme is! String ||
              !themes.contains(theme) ||
              !(scopes[theme] ??= {}).add(id)) {
            throw FormatException(
              'Invalid manifest.json animations[$i].themes',
            );
          }
        }
      }
      if (directory == 'a' && animation['initialTheme'] != null) {
        final theme = animation['initialTheme'];
        if (theme is! String || !themes.contains(theme)) {
          throw FormatException(
            'Invalid manifest.json animations[$i].initialTheme',
          );
        }
        initialThemes[id] = theme;
      }
    }

    for (final entry in initialThemes.entries) {
      if (scopes[entry.value]?.contains(entry.key) == false) {
        throw FormatException('Incompatible initialTheme for ${entry.key}');
      }
    }
    final Object? preferred;
    var startsWithStateMachine = false;
    if (directory == 'animations') {
      preferred = manifest['activeAnimationId'];
    } else {
      final initial = manifest['initial'];
      if (initial != null) {
        if (initial is! Map) {
          throw const FormatException(
            'Expected an object in manifest.json initial',
          );
        }
        preferred = initial['animation'];
        final stateMachine = initial['stateMachine'];
        if (stateMachine != null &&
            (stateMachine is! String || stateMachine.isEmpty)) {
          throw const FormatException(
            'Invalid manifest.json initial.stateMachine',
          );
        }
        startsWithStateMachine = stateMachine != null;
      } else {
        preferred = null;
      }
    }
    if (preferred is! String? ||
        (preferred != null && !ids.contains(preferred))) {
      throw const FormatException('Invalid manifest.json default animation');
    }
    return DotLottieManifest._(
      directory,
      List.unmodifiable(ids),
      preferred ?? (startsWithStateMachine ? null : ids.first),
      List.unmodifiable(themes),
      Map.unmodifiable(initialThemes),
      scopes,
    );
  }
}

bool _validSegment(String name) =>
    name.isNotEmpty &&
    name != '.' &&
    name != '..' &&
    !name.contains('/') &&
    !name.contains(r'\') &&
    !name.contains(':') &&
    !name.contains('\x00');

/// Index headers only. A ZipFileHeader reads the local entry on first access.
final class _Bundle {
  _Bundle(List<int> bytes) {
    final input = InputMemoryStream(bytes);
    for (final header in ZipDirectory().headers(input, verify: true)) {
      if (_entries.length >= 1024) {
        throw const FormatException('Too many dotLottie ZIP entries');
      }
      final name = header.filename;
      final path = name.endsWith('/')
          ? name.substring(0, name.length - 1)
          : name;
      if (!path.split('/').every(_validSegment) || _entries.containsKey(name)) {
        throw FormatException('Invalid or duplicate dotLottie path: $name');
      }
      if (header.diskNumberStart != 0 ||
          header.generalPurposeBitFlag & 1 != 0 ||
          (header.externalFileAttributes >>> 16) & 0xf000 == 0xa000 ||
          (header.compressionMethod != ZipFile.zipCompressionStore &&
              header.compressionMethod != ZipFile.zipCompressionDeflate)) {
        throw FormatException('Unsupported dotLottie ZIP entry: $name');
      }
      _entries[name] = header;
    }
  }

  final _entries = <String, ZipFileHeader>{};

  DotLottieManifest get manifest =>
      DotLottieManifest._parse(read('manifest.json', 256 * 1024));

  ZipFile _file(String name, int limit) {
    final header = _entries[name];
    if (header == null) throw FormatException('Missing dotLottie entry: $name');
    final size = header.uncompressedSize;
    if (size < 0 || size > limit) {
      throw FormatException('dotLottie entry exceeds decode budget: $name');
    }
    final file = header.file;
    if (file == null) {
      throw FormatException('Missing dotLottie local header: $name');
    }
    final stored = header.compressionMethod == ZipFile.zipCompressionStore;
    if (file.flags & 1 != 0 ||
        file.uncompressedSize != size ||
        file.unsupportedMethod != null ||
        file.compressionMethod !=
            (stored ? CompressionType.none : CompressionType.deflate)) {
      throw FormatException('Invalid dotLottie local header: $name');
    }
    return file;
  }

  Uint8List read(String name, int limit) {
    final file = _file(name, limit);
    final stored = file.compressionMethod == CompressionType.none;
    // Only animation JSON can exceed 2 MiB. Manifest and themes are capped
    // at 256 KiB. Avoid preallocating from a ZIP header beyond the default
    // budget even when a caller explicitly allows larger files.
    final size = file.uncompressedSize;
    if (!stored && size >= 16 * 1024 && size <= 16 * 1024 * 1024) {
      final bytes = tryInflateZipEntry(file);
      if (bytes != null) return bytes;
    }
    // archive caps inflation at the validated entry size and checks both CRCs.
    file
      ..verify = true
      ..throwOnError = true;
    final bytes = file.getStream().toUint8List();
    // A stored entry can be a view retaining the whole caller-owned ZIP.
    return stored ? Uint8List.fromList(bytes) : bytes;
  }
}

// A composition owns just the compatible, compressed theme entries. Never
// retain the ZIP (which may contain images and unrelated animations), or
// inflate a theme before the caller selects it.
final class DotLottieThemes {
  DotLottieThemes._(this.animation, this.initial, this._entries);
  final String animation;
  final String? initial;
  final Map<String, _ThemeEntry> _entries;

  Map<String, dynamic> properties(String id) {
    final entry = _entries[id];
    if (entry == null) {
      throw ArgumentError.value(
        id,
        'themeId',
        'Theme unavailable for $animation',
      );
    }
    final name = 't/$id.json';
    final raw = entry.bytes;
    if (raw == null) throw FormatException('Invalid dotLottie entry: $name');
    final data = entry.stored
        ? raw
        : const ZLibDecoder().decodeBytes(
            raw,
            raw: true,
            throwOnError: true,
            maxOutputSize: entry.size,
          );
    if (data.length != entry.size || getCrc32(data) != entry.crc) {
      throw FormatException('Invalid dotLottie entry: $name');
    }
    return _themeProperties(data, name, animation);
  }
}

final class _ThemeEntry {
  const _ThemeEntry(this.bytes, this.size, this.crc, this.stored);
  final Uint8List? bytes;
  final int size, crc;
  final bool stored;
}

(_Bundle, DotLottieManifest, String) _select(
  List<int> bytes,
  String? animationId,
) {
  final bundle = _Bundle(bytes);
  final manifest = bundle.manifest;
  if (animationId != null && !manifest.animationIds.contains(animationId)) {
    throw ArgumentError.value(
      animationId,
      'animationId',
      'Unknown dotLottie animation',
    );
  }
  final id = animationId ?? manifest.defaultAnimationId;
  if (id == null) {
    throw UnsupportedLottieException(
      r'$.initial.stateMachine',
      'dotLottie state machines are unsupported. Specify an animationId',
    );
  }
  return (bundle, manifest, id);
}

const _maxDotLottieImageEntryBytes = 16 * 1024 * 1024;
const _maxDotLottieTotalImageBytes = 32 * 1024 * 1024;

bool _isDotLottieImageEntry(String name) {
  final lower = name.toLowerCase();
  if (lower.startsWith('images/') || lower.startsWith('i/')) {
    return !lower.endsWith('/');
  }
  return lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.webp') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.bmp');
}

(Uint8List, DotLottieThemes) readDotLottieAnimation(
  List<int> bytes,
  String? animationId,
  int maximumBytes, {
  String? themeId,
}) {
  final (json, themes, _) = readDotLottieAnimationWithImages(
    bytes,
    animationId,
    maximumBytes,
    themeId: themeId,
    readImages: false,
  );
  return (json, themes);
}

(Uint8List, DotLottieThemes, Map<String, Uint8List>)
readDotLottieAnimationWithImages(
  List<int> bytes,
  String? animationId,
  int maximumBytes, {
  String? themeId,
  bool readImages = true,
}) {
  final (bundle, manifest, id) = _select(bytes, animationId);
  final json = bundle.read('${manifest._directory}/$id.json', maximumBytes);
  final entries = <String, _ThemeEntry>{};
  // Bound the selected JSON plus retained compressed themes together.
  // Reserve space for the requested theme before optional alternatives.
  var remaining = maximumBytes - json.length;
  final selected = themeId ?? manifest.initialThemes[id];
  final compatible = manifest.themeIdsFor(id);
  for (final theme in [
    if (selected != null && compatible.contains(selected)) selected,
    for (final id in compatible)
      if (id != selected) id,
  ]) {
    final name = 't/$theme.json';
    try {
      final file = bundle._file(name, 256 * 1024);
      if (file.uncompressedSize == 0 ||
          file.crc32 != file.header!.crc32 ||
          file.compressedSize > remaining) {
        throw FormatException('Invalid theme entry: $name');
      }
      final raw = file.getStream(decompress: false).toUint8List();
      if (raw.length != file.compressedSize) {
        throw FormatException('Invalid theme size: $name');
      }
      remaining -= raw.length;
      entries[theme] = _ThemeEntry(
        Uint8List.fromList(raw),
        file.uncompressedSize,
        file.crc32,
        file.compressionMethod == CompressionType.none,
      );
    } on FormatException {
      // A missing or malformed alternate theme must not block playback.
      entries[theme] = const _ThemeEntry(null, 0, 0, false);
    }
  }
  Map<String, Uint8List> images = const <String, Uint8List>{};
  if (readImages) {
    var imageBudget = _maxDotLottieTotalImageBytes;
    Map<String, Uint8List>? extracted;
    for (final entry in bundle._entries.entries) {
      final entryName = entry.key;
      if (!_isDotLottieImageEntry(entryName)) continue;
      final size = entry.value.uncompressedSize;
      if (size <= 0 ||
          size > _maxDotLottieImageEntryBytes ||
          size > imageBudget) {
        continue;
      }
      try {
        final data = bundle.read(entryName, _maxDotLottieImageEntryBytes);
        imageBudget -= data.length;
        (extracted ??= <String, Uint8List>{})[entryName.toLowerCase()] = data;
      } on FormatException {
        // Ignore corrupt/unrelated image entries; compiler reports missing refId.
      }
    }
    if (extracted != null) images = extracted;
  }
  return (
    json,
    DotLottieThemes._(id, manifest.initialThemes[id], entries),
    images,
  );
}

Uint8List decodeDotLottie(
  List<int> bytes,
  String? animationId,
  String? themeId,
  int maximumBytes,
) {
  final (bundle, manifest, id) = _select(bytes, animationId);
  final theme = themeId ?? manifest.initialThemes[id];
  if (theme != null && !manifest.themeIds.contains(theme)) {
    throw ArgumentError.value(theme, 'themeId', 'Unknown dotLottie theme');
  }
  if (theme != null && !manifest._allows(theme, id)) {
    throw ArgumentError.value(theme, 'themeId', 'Theme unavailable for $id');
  }
  final json = bundle.read('${manifest._directory}/$id.json', maximumBytes);
  if (theme == null) return json;
  final entry = 't/$theme.json';
  final overrides = _themeProperties(bundle.read(entry, 256 * 1024), entry, id);
  if (overrides.isEmpty) return json;
  final doc = jsonDecode(utf8.decode(json));
  if (doc is! Map<String, dynamic>) {
    throw const FormatException('Expected animation object');
  }
  final slots = doc['slots'];
  if (slots != null && slots is! Map && !(slots is List && slots.isEmpty)) {
    throw const FormatException('Invalid animation slots');
  }
  doc['slots'] = {
    if (slots is Map) ...slots,
    for (final e in overrides.entries) e.key: {'p': e.value},
  };
  final result = utf8.encode(jsonEncode(doc));
  if (result.length > maximumBytes) {
    throw const FormatException('Themed JSON exceeds decode budget');
  }
  return result;
}

Map<String, dynamic> _themeProperties(
  List<int> bytes,
  String entry,
  String animation,
) {
  final theme = jsonDecode(utf8.decode(bytes));
  final rules = theme is Map ? theme['rules'] : null;
  if (rules is! List) throw FormatException('Expected $entry rules');
  final overrides = <String, Object>{};
  for (var i = 0; i < rules.length; i++) {
    final rule = rules[i];
    final at = '$entry.rules[$i]';
    if (rule is! Map) throw FormatException('Invalid $at');
    final ids = rule['animations'];
    if (ids != null) {
      if (ids is! List || ids.any((id) => id is! String)) {
        throw FormatException('Invalid $at.animations');
      }
      if (!ids.contains(animation)) continue;
    }
    final id = rule['id'];
    if (id is! String || id.isEmpty || overrides.containsKey(id)) {
      throw FormatException('Invalid or duplicate $at.id');
    }
    final expression = rule['expression'];
    if (rule['type'] != 'Color' || (expression != null && expression != '')) {
      throw UnsupportedLottieException(
        at,
        'Expected a Color rule without expressions',
      );
    }
    overrides[id] = _colorProperty(rule, at);
  }
  return overrides;
}

List _rgb(Object? value, String at) {
  if (value is! List ||
      (value.length != 3 && value.length != 4) ||
      value.any((v) => v is! num || !v.isFinite || v < 0 || v > 1)) {
    throw FormatException('Invalid $at.value');
  }
  // Some exporters include a trailing opaque alpha.
  if (value.length == 4 && value[3] != 1) {
    throw UnsupportedLottieException('$at.value', 'Theme color alpha');
  }
  return value;
}

// Translate once at decode time, so themes use the normal color track,
// including gamma-correct interpolation, hold frames and reverse seeks.
Map<String, Object> _colorProperty(Map rule, String at) {
  if (!rule.containsKey('keyframes')) {
    return {'a': 0, 'k': _rgb(rule['value'], at)};
  }
  final keys = rule['keyframes'];
  if (rule.containsKey('value') || keys is! List || keys.isEmpty) {
    throw FormatException('Invalid $at.keyframes');
  }
  final track = <Map<String, Object>>[];
  num previous = double.negativeInfinity;
  for (var i = 0; i < keys.length; i++) {
    final key = keys[i];
    final path = '$at.keyframes[$i]';
    if (key is! Map) throw FormatException('Invalid $path');
    final time = key['frame'];
    if (time is! num || !time.isFinite || time <= previous) {
      throw FormatException('Invalid $path.frame');
    }
    previous = time;
    if (key.containsKey('hold') && key['hold'] is! bool) {
      throw FormatException('Invalid $path.hold');
    }
    final sample = <String, Object>{
      't': time,
      's': _rgb(key['value'], path),
      if (key['hold'] == true) 'h': 1,
    };
    for (final (field, target) in [('inTangent', 'i'), ('outTangent', 'o')]) {
      if (!key.containsKey(field)) continue;
      final tangent = key[field];
      if (tangent is! Map) throw FormatException('Invalid $path.$field');
      // Color tracks use one easing curve shared by all three channels.
      for (final axis in ['x', 'y']) {
        final v = tangent[axis];
        if (v is num && v.isFinite) continue;
        if (v is! List ||
            (v.length != 1 && v.length != 3) ||
            v.any((n) => n is! num || !n.isFinite || n != v.first)) {
          throw UnsupportedLottieException(
            '$path.$field.$axis',
            'Expected shared RGB easing',
          );
        }
      }
      sample[target] = tangent;
    }
    if (sample.containsKey('i') || sample.containsKey('o')) {
      sample['i'] ??= const {'x': 1, 'y': 1};
      sample['o'] ??= const {'x': 0, 'y': 0};
    }
    track.add(sample);
  }
  return {'a': 1, 'k': track};
}
