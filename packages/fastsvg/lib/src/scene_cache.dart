import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:flutter/services.dart';

/// Bounded LRU in-memory cache of compiled [FastSvgScene] instances shared
/// across `FastSvg.asset`, `FastSvg.network`, and `FastSvg.file` widgets.
///
/// Reusing the same immutable [FastSvgScene] object across repeated widgets
/// avoids redundant XML parsing and maximizes hit rates in
/// `FastSvgRasterCache` and the retained vector DisplayList cache.
///
/// Concurrent requests for the same source are coalesced with
/// reference-counted cancellation via [FastSvgCancelToken].
final class FastSvgSceneCache {
  FastSvgSceneCache({this.maxEntries = 256}) {
    RangeError.checkNotNegative(maxEntries, 'maxEntries');
  }

  /// Default shared scene cache used by [FastSvg] widgets when no custom
  /// `sceneCache` is provided.
  static final FastSvgSceneCache instance = FastSvgSceneCache();

  /// Maximum number of compiled [FastSvgScene] entries kept in memory.
  final int maxEntries;

  final _entries = <Object, FastSvgScene>{};
  final _coalescer = SvgRequestCoalescer<FastSvgScene>();

  /// Current number of cached scenes.
  int get length => _entries.length;

  /// Number of distinct in-flight loads currently being coalesced.
  int get inFlightCount => _coalescer.inFlightCount;

  /// Clears all cached scenes from memory.
  void clear() {
    _entries.clear();
  }

  FastSvgScene? _get(Object key) {
    final existing = _entries.remove(key);
    if (existing != null) {
      _entries[key] = existing;
    }
    return existing;
  }

  void _put(Object key, FastSvgScene scene) {
    if (maxEntries <= 0) return;
    _entries.remove(key);
    _entries[key] = scene;
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  static _AssetSceneKey _assetKey(
    AssetBundle bundle,
    String assetKey,
    SvgCompileOptions compileOptions,
  ) => _AssetSceneKey(bundle, assetKey, compileOptions);

  static _NetworkSceneKey _networkKey(
    Uri uri,
    Map<String, String>? headers,
    SvgCompileOptions compileOptions,
    String? sourceCacheDirectory,
    int? maximumBytes,
    FastSvgNetworkByteLoader? loader,
  ) => _NetworkSceneKey(
    canonicalSvgNetworkKey(uri, headers),
    compileOptions,
    sourceCacheDirectory,
    maximumBytes,
    loader,
  );

  /// Synchronously looks up a previously compiled asset scene without starting
  /// an async load.
  FastSvgScene? peekAsset(
    AssetBundle bundle,
    String assetKey, {
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
  }) => _get(_assetKey(bundle, assetKey, compileOptions));

  /// Synchronously looks up a previously compiled network scene without
  /// starting an HTTP request.
  FastSvgScene? peekNetwork(
    Uri uri, {
    Map<String, String>? headers,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    String? sourceCacheDirectory,
    int? maximumBytes,
    FastSvgNetworkByteLoader? loader,
  }) => _get(
    _networkKey(
      uri,
      headers,
      compileOptions,
      sourceCacheDirectory,
      maximumBytes,
      loader,
    ),
  );

  /// Removes a cached asset entry, returning `true` if one was present.
  bool evictAsset(
    AssetBundle bundle,
    String assetKey, {
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
  }) => _entries.remove(_assetKey(bundle, assetKey, compileOptions)) != null;

  /// Removes a cached network entry, returning `true` if one was present.
  bool evictNetwork(
    Uri uri, {
    Map<String, String>? headers,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    String? sourceCacheDirectory,
    int? maximumBytes,
    FastSvgNetworkByteLoader? loader,
  }) =>
      _entries.remove(
        _networkKey(
          uri,
          headers,
          compileOptions,
          sourceCacheDirectory,
          maximumBytes,
          loader,
        ),
      ) !=
      null;

  /// Removes all cached revisions for a local file [path], returning how many
  /// entries were removed.
  int evictFilePath(String path) {
    final toRemove = <Object>[];
    for (final key in _entries.keys) {
      if (key is _FileSceneKey &&
          (key.requestedPath == path || key.stat.resolvedPath == path)) {
        toRemove.add(key);
      }
    }
    for (final key in toRemove) {
      _entries.remove(key);
    }
    return toRemove.length;
  }

  /// Loads and compiles an SVG asset from [bundle], sharing both in-flight
  /// loads and the resulting immutable [FastSvgScene].
  Future<FastSvgScene> loadAsset(
    AssetBundle bundle,
    String assetKey, {
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    bool forceReload = false,
  }) {
    if (cancelToken?.isCancelled ?? false) {
      return Future<FastSvgScene>.error(
        const FastSvgNetworkCancelledException(),
      );
    }
    final key = _assetKey(bundle, assetKey, compileOptions);
    if (!forceReload) {
      final cached = _get(key);
      if (cached != null) return Future<FastSvgScene>.value(cached);
    } else {
      _entries.remove(key);
    }
    return _coalescer.run(
      key,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        final data = await bundle.load(assetKey);
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final scene = FastSvgDocument.parseBytes(
          bytes,
          options: compileOptions,
        );
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        _put(key, scene);
        return scene;
      },
    );
  }

  /// Fetches and compiles a remote SVG from [uri], sharing both in-flight
  /// requests and the resulting immutable [FastSvgScene].
  Future<FastSvgScene> loadNetwork(
    Uri uri, {
    Map<String, String>? headers,
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int? maximumBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? loader,
    bool forceReload = false,
  }) {
    if (cancelToken?.isCancelled ?? false) {
      return Future<FastSvgScene>.error(
        const FastSvgNetworkCancelledException(),
      );
    }
    final key = _networkKey(
      uri,
      headers,
      compileOptions,
      sourceCacheDirectory,
      maximumBytes,
      loader,
    );
    if (!forceReload) {
      final cached = _get(key);
      if (cached != null) return Future<FastSvgScene>.value(cached);
    } else {
      _entries.remove(key);
    }
    return _coalescer.run(
      key,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        final scene = await FastSvgDocument.loadNetwork(
          uri,
          headers: headers,
          options: compileOptions,
          cancelToken: sharedToken,
          sourceCacheDirectory: sourceCacheDirectory,
          maximumBytes: maximumBytes,
          maximumSourceCacheBytes: maximumSourceCacheBytes,
          responseTimeout: responseTimeout,
          loader: loader,
        );
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        _put(key, scene);
        return scene;
      },
    );
  }

  /// Stats, reads, and compiles a local SVG file at [path].
  ///
  /// The cache key incorporates the file's resolved path, byte size, and
  /// last-modified timestamp, so edits to a file on disk are picked up
  /// automatically while unchanged files hit memory without re-reading or
  /// re-parsing.
  Future<FastSvgScene> loadFile(
    String path, {
    SvgCompileOptions compileOptions = const SvgCompileOptions(),
    int? maximumBytes,
    FastSvgCancelToken? cancelToken,
    bool forceReload = false,
  }) async {
    if (cancelToken?.isCancelled ?? false) {
      throw const FastSvgNetworkCancelledException();
    }
    final stat = await FastSvgDocument.statFile(path, cancelToken: cancelToken);
    final effectiveMaxBytes =
        maximumBytes ?? compileOptions.limits.maxSourceBytes;
    if (effectiveMaxBytes <= 0) {
      throw ArgumentError.value(effectiveMaxBytes, 'maximumBytes');
    }
    if (stat.size > effectiveMaxBytes) {
      throw FastSvgFileException(
        path,
        'File size (${stat.size} bytes) exceeds limit ($effectiveMaxBytes bytes)',
      );
    }
    final key = _FileSceneKey(path, stat, compileOptions);
    if (!forceReload) {
      final cached = _get(key);
      if (cached != null) return cached;
    } else {
      _entries.remove(key);
    }
    // Evict older revisions of the same (resolvedPath, compileOptions) so
    // repeated edits to one file do not fill the LRU cache.
    _evictStaleFileRevisions(stat.resolvedPath, compileOptions, keep: key);

    return _coalescer.run(
      key,
      cancelToken: cancelToken,
      start: (sharedToken) async {
        final bytes = await FastSvgDocument.readFileBytes(
          stat.resolvedPath,
          maximumBytes: effectiveMaxBytes,
          cancelToken: sharedToken,
        );
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        final scene = FastSvgDocument.parseBytes(
          bytes,
          options: compileOptions,
        );
        if (sharedToken.isCancelled) {
          throw const FastSvgNetworkCancelledException();
        }
        _put(key, scene);
        return scene;
      },
    );
  }

  void _evictStaleFileRevisions(
    String resolvedPath,
    SvgCompileOptions compileOptions, {
    required _FileSceneKey keep,
  }) {
    final stale = <Object>[];
    for (final k in _entries.keys) {
      if (k is _FileSceneKey &&
          k != keep &&
          k.stat.resolvedPath == resolvedPath &&
          k.compileOptions == compileOptions) {
        stale.add(k);
      }
    }
    for (final k in stale) {
      _entries.remove(k);
    }
  }
}

final class _AssetSceneKey {
  const _AssetSceneKey(this.bundle, this.assetKey, this.compileOptions);

  final AssetBundle bundle;
  final String assetKey;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AssetSceneKey &&
          other.bundle == bundle &&
          other.assetKey == assetKey &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(bundle, assetKey, compileOptions);
}

final class _NetworkSceneKey {
  const _NetworkSceneKey(
    this.canonicalRequest,
    this.compileOptions,
    this.sourceCacheDirectory,
    this.maximumBytes,
    this.loader,
  );

  final String canonicalRequest;
  final SvgCompileOptions compileOptions;
  final String? sourceCacheDirectory;
  final int? maximumBytes;
  final FastSvgNetworkByteLoader? loader;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NetworkSceneKey &&
          other.canonicalRequest == canonicalRequest &&
          other.compileOptions == compileOptions &&
          other.sourceCacheDirectory == sourceCacheDirectory &&
          other.maximumBytes == maximumBytes &&
          other.loader == loader;

  @override
  int get hashCode => Object.hash(
    canonicalRequest,
    compileOptions,
    sourceCacheDirectory,
    maximumBytes,
    loader,
  );
}

final class _FileSceneKey {
  const _FileSceneKey(this.requestedPath, this.stat, this.compileOptions);

  final String requestedPath;
  final FastSvgFileStat stat;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _FileSceneKey &&
          other.stat == stat &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(stat, compileOptions);
}
