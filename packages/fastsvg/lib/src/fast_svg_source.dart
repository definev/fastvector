import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'file_type.dart';

/// Describes any synchronous or asynchronous SVG source that can be loaded by
/// [AnimatedFastSvg] or [FastSvgMorph].
///
/// Using [FastSvgSource] lets a single [AnimatedFastSvg.source] widget
/// morph seamlessly even across different source types (for example, from a
/// bundled asset icon to a freshly fetched network SVG or local file).
sealed class FastSvgSource {
  const FastSvgSource();

  /// Wraps a precompiled [FastSvgScene].
  const factory FastSvgSource.scene(FastSvgScene scene) = FastSvgSceneSource;

  /// Parses an inline SVG XML [svg] string.
  const factory FastSvgSource.string(
    String svg, {
    SvgCompileOptions compileOptions,
  }) = FastSvgStringSource;

  /// Parses UTF-8 SVG [bytes].
  const factory FastSvgSource.memory(
    Uint8List bytes, {
    SvgCompileOptions compileOptions,
  }) = FastSvgMemorySource;

  /// Loads an SVG asset from [bundle] (or [DefaultAssetBundle]).
  const factory FastSvgSource.asset(
    String assetName, {
    AssetBundle? bundle,
    String? package,
    SvgCompileOptions compileOptions,
  }) = FastSvgAssetSource;

  /// Reads a local SVG [file] on platforms with `dart:io` filesystem access.
  factory FastSvgSource.file(
    File file, {
    int? maximumFileBytes,
    SvgCompileOptions compileOptions,
  }) = FastSvgFileSource;

  /// Reads a local SVG file at [path] on platforms with `dart:io` access.
  const factory FastSvgSource.filePath(
    String path, {
    int? maximumFileBytes,
    SvgCompileOptions compileOptions,
  }) = FastSvgFileSource.path;

  /// Fetches a remote SVG from [url] over HTTP(S).
  const factory FastSvgSource.network(
    String url, {
    Map<String, String>? headers,
    String? sourceCacheDirectory,
    int? maximumNetworkBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout,
    FastSvgNetworkByteLoader? networkLoader,
    SvgCompileOptions compileOptions,
  }) = FastSvgNetworkSource;
}

/// A precompiled [FastSvgScene] source.
final class FastSvgSceneSource extends FastSvgSource {
  const FastSvgSceneSource(this.scene);

  final FastSvgScene scene;

  @override
  bool operator ==(Object other) =>
      other is FastSvgSceneSource && identical(other.scene, scene);

  @override
  int get hashCode => identityHashCode(scene);
}

/// An inline SVG XML string source.
final class FastSvgStringSource extends FastSvgSource {
  const FastSvgStringSource(
    this.svg, {
    this.compileOptions = const SvgCompileOptions(),
  });

  final String svg;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgStringSource &&
          other.svg == svg &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(svg, compileOptions);
}

/// An in-memory UTF-8 SVG byte buffer source.
final class FastSvgMemorySource extends FastSvgSource {
  const FastSvgMemorySource(
    this.bytes, {
    this.compileOptions = const SvgCompileOptions(),
  });

  final Uint8List bytes;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgMemorySource &&
          identical(other.bytes, bytes) &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(identityHashCode(bytes), compileOptions);
}

/// A Flutter asset SVG source.
final class FastSvgAssetSource extends FastSvgSource {
  const FastSvgAssetSource(
    this.assetName, {
    this.bundle,
    this.package,
    this.compileOptions = const SvgCompileOptions(),
  });

  final String assetName;
  final AssetBundle? bundle;
  final String? package;
  final SvgCompileOptions compileOptions;

  String get resolvedAssetKey =>
      package == null ? assetName : 'packages/$package/$assetName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgAssetSource &&
          other.resolvedAssetKey == resolvedAssetKey &&
          other.bundle == bundle &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(resolvedAssetKey, bundle, compileOptions);
}

/// A local filesystem SVG source.
final class FastSvgFileSource extends FastSvgSource {
  FastSvgFileSource(
    File file, {
    this.maximumFileBytes,
    this.compileOptions = const SvgCompileOptions(),
  }) : path = file.path;

  const FastSvgFileSource.path(
    this.path, {
    this.maximumFileBytes,
    this.compileOptions = const SvgCompileOptions(),
  });

  final String path;
  final int? maximumFileBytes;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgFileSource &&
          other.path == path &&
          other.maximumFileBytes == maximumFileBytes &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(path, maximumFileBytes, compileOptions);
}

/// A remote HTTP(S) SVG source.
final class FastSvgNetworkSource extends FastSvgSource {
  const FastSvgNetworkSource(
    this.url, {
    this.headers,
    this.sourceCacheDirectory,
    this.maximumNetworkBytes,
    this.maximumSourceCacheBytes,
    this.responseTimeout = const Duration(seconds: 30),
    this.networkLoader,
    this.compileOptions = const SvgCompileOptions(),
  });

  final String url;
  final Map<String, String>? headers;
  final String? sourceCacheDirectory;
  final int? maximumNetworkBytes;
  final int? maximumSourceCacheBytes;
  final Duration responseTimeout;
  final FastSvgNetworkByteLoader? networkLoader;
  final SvgCompileOptions compileOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastSvgNetworkSource &&
          other.url == url &&
          mapEquals(other.headers, headers) &&
          other.sourceCacheDirectory == sourceCacheDirectory &&
          other.maximumNetworkBytes == maximumNetworkBytes &&
          other.maximumSourceCacheBytes == maximumSourceCacheBytes &&
          other.responseTimeout == responseTimeout &&
          other.networkLoader == networkLoader &&
          other.compileOptions == compileOptions;

  @override
  int get hashCode => Object.hash(
    url,
    headers == null
        ? null
        : Object.hashAllUnordered(
            headers!.entries.map((e) => Object.hash(e.key, e.value)),
          ),
    sourceCacheDirectory,
    maximumNetworkBytes,
    maximumSourceCacheBytes,
    responseTimeout,
    networkLoader,
    compileOptions,
  );
}
