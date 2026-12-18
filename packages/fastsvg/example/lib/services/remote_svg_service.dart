import 'dart:collection';
import 'dart:convert';

import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Styling profile of a remote SVG icon pack.
enum IconPackKind {
  /// Stroke/monochrome icons authored with `currentColor` — supports live
  /// color, palette, and `strokeWidthScale` runtime styling.
  stroke,

  /// Solid/duotone icons authored with `currentColor` and opacity layers.
  duotone,

  /// Multi-color brand logos or flat SVG illustrations/emojis.
  multicolor,
}

/// Metadata and curated top-of-list entries for a popular remote SVG icon pack.
final class IconPackSpec {
  const IconPackSpec({
    required this.prefix,
    required this.name,
    required this.tagline,
    required this.totalLabel,
    required this.kind,
    required this.curatedIcons,
  });

  final String prefix;
  final String name;
  final String tagline;
  final String totalLabel;
  final IconPackKind kind;
  final List<String> curatedIcons;

  String svgUrlFor(String iconName) =>
      'https://api.iconify.design/$prefix/$iconName.svg';

  Uri catalogUri() =>
      Uri.https('cdn.jsdelivr.net', '/npm/@iconify-json/$prefix/icons.json');
}

/// Compact raw SVG definition stored in memory for lazy on-demand compilation.
final class RawSvgEntry {
  const RawSvgEntry({
    required this.body,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String body;
  final double left;
  final double top;
  final double width;
  final double height;
}

/// Full remote catalog for an icon pack (thousands of icons), ready for
/// zero-pagination infinite scrolling and instant 0 ms local search.
final class RemoteIconCatalog {
  const RemoteIconCatalog({
    required this.pack,
    required this.names,
    required this.entries,
    required this.networkMs,
    required this.payloadBytes,
    required this.fromCache,
  });

  final IconPackSpec pack;
  final List<String> names;
  final Map<String, RawSvgEntry> entries;
  final int networkMs;
  final int payloadBytes;
  final bool fromCache;

  int get totalIcons => names.length;

  RemoteIconCatalog asCached() => fromCache
      ? this
      : RemoteIconCatalog(
          pack: pack,
          names: names,
          entries: entries,
          networkMs: 0,
          payloadBytes: payloadBytes,
          fromCache: true,
        );

  /// Instant multi-token substring filter across all icons in the catalog.
  List<String> filter(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return names;
    final terms = normalized
        .split(RegExp(r'[\s\-_]+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    if (terms.isEmpty) return names;
    return [
      for (final name in names)
        if (_matchesAll(name, terms)) name,
    ];
  }

  static bool _matchesAll(String name, List<String> terms) {
    for (final term in terms) {
      if (!name.contains(term)) return false;
    }
    return true;
  }
}

/// A compiled remote SVG icon with live parse telemetry.
final class RemoteSvgIcon {
  const RemoteSvgIcon({
    required this.key,
    required this.packPrefix,
    required this.name,
    required this.url,
    required this.rawSvg,
    required this.scene,
    required this.parseUs,
    required this.byteLength,
    required this.fromCache,
  });

  final String key;
  final String packPrefix;
  final String name;
  final String url;
  final String rawSvg;
  final FastSvgScene scene;
  final int parseUs;
  final int byteLength;
  final bool fromCache;

  RemoteSvgIcon asCached() => fromCache
      ? this
      : RemoteSvgIcon(
          key: key,
          packPrefix: packPrefix,
          name: name,
          url: url,
          rawSvg: rawSvg,
          scene: scene,
          parseUs: parseUs,
          byteLength: byteLength,
          fromCache: true,
        );
}

/// Popular open-source SVG icon sets served via jsDelivr `@iconify-json` CDN.
const List<IconPackSpec> famousIconPacks = [
  IconPackSpec(
    prefix: 'lucide',
    name: 'Lucide',
    tagline: 'Clean stroke icons · supports live stroke scale & color',
    totalLabel: '2.2k+',
    kind: IconPackKind.stroke,
    curatedIcons: [
      'rocket',
      'sparkles',
      'flame',
      'shield-check',
      'heart',
      'bell',
      'compass',
      'cpu',
      'layers',
      'zap',
      'globe',
      'lock',
      'camera',
      'wallet',
      'map-pin',
      'terminal',
      'trophy',
      'wifi',
      'battery-charging',
      'calendar',
      'sliders-horizontal',
      'cloud',
      'code-2',
      'palette',
    ],
  ),
  IconPackSpec(
    prefix: 'tabler',
    name: 'Tabler',
    tagline: 'Pixel-perfect 2px stroke UI set',
    totalLabel: '6.9k+',
    kind: IconPackKind.stroke,
    curatedIcons: [
      'rocket',
      'sparkles',
      'flame',
      'shield-check',
      'heart',
      'bell',
      'compass',
      'cpu',
      'stack-2',
      'bolt',
      'world',
      'lock',
      'camera',
      'wallet',
      'map-pin',
      'terminal-2',
      'trophy',
      'wifi',
      'battery-charging',
      'calendar',
      'adjustments',
      'cloud',
      'code',
      'palette',
    ],
  ),
  IconPackSpec(
    prefix: 'heroicons',
    name: 'Heroicons',
    tagline: 'Hand-crafted Tailwind Labs UI icons',
    totalLabel: '1.2k+',
    kind: IconPackKind.stroke,
    curatedIcons: [
      'rocket-launch',
      'sparkles',
      'fire',
      'shield-check',
      'heart',
      'bell',
      'globe-alt',
      'cpu-chip',
      'square-3-stack-3d',
      'bolt',
      'lock-closed',
      'camera',
      'wallet',
      'map-pin',
      'command-line',
      'trophy',
      'wifi',
      'calendar-days',
      'adjustments-horizontal',
      'cloud',
      'code-bracket',
      'paint-brush',
      'star',
      'home',
    ],
  ),
  IconPackSpec(
    prefix: 'ph',
    name: 'Phosphor',
    tagline: 'Expressive duotone layers · great with FastSvgPalette',
    totalLabel: '9k+',
    kind: IconPackKind.duotone,
    curatedIcons: [
      'rocket-duotone',
      'sparkle-duotone',
      'fire-duotone',
      'shield-check-duotone',
      'heart-duotone',
      'bell-duotone',
      'compass-duotone',
      'cpu-duotone',
      'stack-duotone',
      'lightning-duotone',
      'globe-duotone',
      'lock-duotone',
      'camera-duotone',
      'wallet-duotone',
      'map-pin-duotone',
      'terminal-duotone',
      'trophy-duotone',
      'wifi-high-duotone',
      'calendar-duotone',
      'sliders-duotone',
      'cloud-duotone',
      'code-duotone',
      'palette-duotone',
      'planet-duotone',
    ],
  ),
  IconPackSpec(
    prefix: 'material-symbols',
    name: 'Material',
    tagline: 'Google Material Symbols Rounded',
    totalLabel: '15k+',
    kind: IconPackKind.duotone,
    curatedIcons: [
      'rocket-launch-rounded',
      'auto-awesome-rounded',
      'local-fire-department-rounded',
      'verified-user-rounded',
      'favorite-rounded',
      'notifications-rounded',
      'explore-rounded',
      'memory-rounded',
      'layers-rounded',
      'bolt-rounded',
      'public-rounded',
      'lock-rounded',
      'photo-camera-rounded',
      'account-balance-wallet-rounded',
      'location-on-rounded',
      'terminal-rounded',
      'star-rounded',
      'wifi-rounded',
      'calendar-month-rounded',
      'tune-rounded',
      'cloud-rounded',
      'code-rounded',
      'palette-rounded',
      'home-rounded',
    ],
  ),
  IconPackSpec(
    prefix: 'solar',
    name: 'Solar',
    tagline: 'Modern bold-duotone mobile icons',
    totalLabel: '10k+',
    kind: IconPackKind.duotone,
    curatedIcons: [
      'rocket-2-bold-duotone',
      'stars-bold-duotone',
      'fire-bold-duotone',
      'shield-check-bold-duotone',
      'heart-bold-duotone',
      'bell-bold-duotone',
      'compass-bold-duotone',
      'cpu-bolt-bold-duotone',
      'layers-bold-duotone',
      'bolt-bold-duotone',
      'global-bold-duotone',
      'lock-bold-duotone',
      'camera-bold-duotone',
      'wallet-bold-duotone',
      'map-point-bold-duotone',
      'code-square-bold-duotone',
      'cup-star-bold-duotone',
      'wi-fi-router-bold-duotone',
      'calendar-bold-duotone',
      'tuning-2-bold-duotone',
      'cloud-bold-duotone',
      'palette-bold-duotone',
      'home-2-bold-duotone',
      'planet-bold-duotone',
    ],
  ),
  IconPackSpec(
    prefix: 'devicon',
    name: 'Devicon',
    tagline: 'Full-color developer technology logos',
    totalLabel: '1.2k+',
    kind: IconPackKind.multicolor,
    curatedIcons: [
      'flutter',
      'dart',
      'apple',
      'android',
      'rust',
      'swift',
      'kotlin',
      'typescript',
      'react',
      'nextjs',
      'docker',
      'kubernetes',
      'firebase',
      'supabase',
      'figma',
      'github',
      'vscode',
      'linux',
      'python',
      'go',
      'cplusplus',
      'wasm',
      'tailwindcss',
      'postgresql',
    ],
  ),
  IconPackSpec(
    prefix: 'fluent-emoji-flat',
    name: 'Fluent Emoji',
    tagline: 'Multi-color Microsoft Fluent flat vector emojis',
    totalLabel: '3.1k+',
    kind: IconPackKind.multicolor,
    curatedIcons: [
      'rocket',
      'sparkles',
      'fire',
      'glowing-star',
      'red-heart',
      'bell',
      'compass',
      'high-voltage',
      'globe-showing-americas',
      'locked',
      'camera',
      'trophy',
      'artist-palette',
      'gem-stone',
      'crown',
      'rainbow',
      'comet',
      'robot',
      'unicorn',
      'party-popper',
      'crystal-ball',
      'video-game',
      'headphone',
      'laptop',
    ],
  ),
];

/// Quick-pick remote SVG URLs for testing direct server `.svg` loading.
const List<({String label, String url})> sampleDirectSvgUrls = [
  (label: 'Lucide Rocket', url: 'https://api.iconify.design/lucide/rocket.svg'),
  (
    label: 'Devicon Flutter',
    url: 'https://api.iconify.design/devicon/flutter.svg',
  ),
  (
    label: 'Fluent Unicorn',
    url: 'https://api.iconify.design/fluent-emoji-flat/unicorn.svg',
  ),
  (
    label: 'Solar Planet',
    url: 'https://api.iconify.design/solar/planet-bold-duotone.svg',
  ),
];

/// Top-level isolate worker that decodes an Iconify `icons.json` payload
/// without stalling the Flutter UI thread.
({List<String> names, Map<String, RawSvgEntry> entries}) _decodeCatalogPayload(
  ({String body, List<String> curated}) args,
) {
  final data = json.decode(args.body) as Map<String, dynamic>;
  final defaultW = (data['width'] as num?)?.toDouble() ?? 24.0;
  final defaultH = (data['height'] as num?)?.toDouble() ?? 24.0;
  final rawIcons = (data['icons'] as Map<String, dynamic>?) ?? const {};

  final entries = <String, RawSvgEntry>{};
  for (final e in rawIcons.entries) {
    final map = e.value;
    if (map is! Map<String, dynamic>) continue;
    final body = map['body'] as String?;
    if (body == null || body.isEmpty) continue;
    entries[e.key] = RawSvgEntry(
      body: body,
      left: (map['left'] as num?)?.toDouble() ?? 0.0,
      top: (map['top'] as num?)?.toDouble() ?? 0.0,
      width: (map['width'] as num?)?.toDouble() ?? defaultW,
      height: (map['height'] as num?)?.toDouble() ?? defaultH,
    );
  }

  // Place curated popular icons at the top, followed seamlessly by every
  // remaining icon in the pack for continuous infinite scrolling.
  final seen = <String>{};
  final orderedNames = <String>[];
  for (final c in args.curated) {
    if (entries.containsKey(c) && seen.add(c)) {
      orderedNames.add(c);
    }
  }
  for (final key in entries.keys) {
    if (seen.add(key)) {
      orderedNames.add(key);
    }
  }

  return (names: orderedNames, entries: entries);
}

/// Fetches full icon-pack catalogs from CDN and compiles individual
/// [FastSvgScene]s lazily on demand as tiles enter the viewport.
class RemoteSvgRepository {
  RemoteSvgRepository({
    http.Client? client,
    this.maxCompiledScenes = 450,
    bool? decodeInIsolate,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _decodeInIsolate = decodeInIsolate ?? (client == null);

  static const _headers = <String, String>{
    'Accept': 'application/json, image/svg+xml, */*',
  };

  final http.Client _client;
  final bool _ownsClient;
  final bool _decodeInIsolate;
  final int maxCompiledScenes;

  final Map<String, RemoteIconCatalog> _catalogCache = {};
  final LinkedHashMap<String, RemoteSvgIcon> _compiledLru =
      LinkedHashMap<String, RemoteSvgIcon>();

  int _totalCompiledCount = 0;
  int _totalParseUs = 0;

  int get compiledCount => _totalCompiledCount;
  int get cachedSceneCount => _compiledLru.length;
  int get avgParseUs => _totalCompiledCount == 0
      ? 0
      : (_totalParseUs / _totalCompiledCount).round();

  void clearCache() {
    _catalogCache.clear();
    _compiledLru.clear();
    _totalCompiledCount = 0;
    _totalParseUs = 0;
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Loads the complete icon catalog for [pack] (thousands of icons) in a
  /// single gzipped CDN fetch and caches it in memory.
  Future<RemoteIconCatalog> loadCatalog(
    IconPackSpec pack, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _catalogCache[pack.prefix];
      if (cached != null) return cached.asCached();
    }

    final uri = pack.catalogUri();
    final sw = Stopwatch()..start();
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 18));
    sw.stop();

    if (response.statusCode != 200) {
      throw Exception('CDN returned HTTP ${response.statusCode} for $uri');
    }

    final payloadBytes = response.bodyBytes.length;
    final payload = (body: response.body, curated: pack.curatedIcons);
    final decoded = _decodeInIsolate
        ? await compute(_decodeCatalogPayload, payload)
        : _decodeCatalogPayload(payload);

    final catalog = RemoteIconCatalog(
      pack: pack,
      names: decoded.names,
      entries: decoded.entries,
      networkMs: sw.elapsedMilliseconds,
      payloadBytes: payloadBytes,
      fromCache: false,
    );
    _catalogCache[pack.prefix] = catalog;
    return catalog;
  }

  /// Lazily compiles [iconName] from [catalog] into a [RemoteSvgIcon] backed
  /// by a bounded LRU cache so scrolling through 15,000+ icons stays smooth
  /// and memory-bounded.
  RemoteSvgIcon? getOrCompile(RemoteIconCatalog catalog, String iconName) {
    final key = '${catalog.pack.prefix}:$iconName';
    final hit = _compiledLru.remove(key);
    if (hit != null) {
      _compiledLru[key] = hit;
      return hit.asCached();
    }

    final raw = catalog.entries[iconName];
    if (raw == null) return null;

    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'viewBox="${_fmt(raw.left)} ${_fmt(raw.top)} ${_fmt(raw.width)} ${_fmt(raw.height)}" '
        'width="${_fmt(raw.width)}" height="${_fmt(raw.height)}">${raw.body}</svg>';

    final sw = Stopwatch()..start();
    final FastSvgScene scene;
    try {
      scene = FastSvgDocument.parse(svg);
    } catch (_) {
      return null;
    }
    sw.stop();

    final parseUs = sw.elapsedMicroseconds;
    _totalCompiledCount++;
    _totalParseUs += parseUs;

    final icon = RemoteSvgIcon(
      key: key,
      packPrefix: catalog.pack.prefix,
      name: iconName,
      url: catalog.pack.svgUrlFor(iconName),
      rawSvg: svg,
      scene: scene,
      parseUs: parseUs,
      byteLength: svg.length,
      fromCache: false,
    );

    if (_compiledLru.length >= maxCompiledScenes) {
      _compiledLru.remove(_compiledLru.keys.first);
    }
    _compiledLru[key] = icon;
    return icon;
  }

  /// Downloads and compiles any direct remote `.svg` URL.
  ///
  /// Uses [FastSvgDocument.fetchNetworkBytes] by default (for redirect/header
  /// hardening, streaming byte limits, and [FastSvgCancelToken] support), or
  /// the injected [http.Client] when provided in tests.
  Future<({RemoteSvgIcon icon, int networkMs})> fetchDirectSvgUrl(
    String rawUrl, {
    FastSvgCancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw const FormatException(
        'Please enter a valid http:// or https:// SVG URL.',
      );
    }

    final netSw = Stopwatch()..start();
    final Uint8List bytes;
    if (_ownsClient) {
      final result = await FastSvgDocument.fetchNetworkBytes(
        uri,
        headers: _headers,
        cancelToken: cancelToken,
        responseTimeout: const Duration(seconds: 15),
      );
      bytes = result.bytes;
    } else {
      if (cancelToken?.isCancelled ?? false) {
        throw const FastSvgNetworkCancelledException();
      }
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (cancelToken?.isCancelled ?? false) {
        throw const FastSvgNetworkCancelledException();
      }
      if (response.statusCode != 200) {
        throw FastSvgNetworkException(
          uri,
          'Unexpected HTTP status ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
      bytes = response.bodyBytes;
    }
    netSw.stop();

    final svgText = utf8.decode(bytes, allowMalformed: true);
    final parseSw = Stopwatch()..start();
    final scene = FastSvgDocument.parse(svgText);
    parseSw.stop();

    final lastSegment = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last.replaceAll('.svg', '')
        : uri.host;

    final icon = RemoteSvgIcon(
      key: 'url:$rawUrl',
      packPrefix: 'url',
      name: lastSegment.isEmpty ? 'remote' : lastSegment,
      url: uri.toString(),
      rawSvg: svgText,
      scene: scene,
      parseUs: parseSw.elapsedMicroseconds,
      byteLength: bytes.length,
      fromCache: false,
    );

    return (icon: icon, networkMs: netSw.elapsedMilliseconds);
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();
}
