import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';
import 'package:flutter/scheduler.dart';

import 'flutter_image.dart';
import 'pixel_bridge.dart';

/// Reference-counted GPU texture handle managed by [FlutterVectorImageCache].
///
/// Widgets and render objects call [pin] while displaying [image] and [unpin]
/// when releasing it. An evicted handle's [ui.Image] is disposed only after
/// [pinCount] reaches zero and the current Flutter frame completes, preventing
/// use-after-dispose crashes on the Raster thread.
final class FlutterVectorImageHandle {
  FlutterVectorImageHandle._({
    required this.vectorImage,
    required this.byteSize,
  });

  final FlutterVectorImage vectorImage;
  final int byteSize;

  ui.Image get image => vectorImage.image;
  int get width => vectorImage.width;
  int get height => vectorImage.height;

  int _pinCount = 0;
  bool _evicted = false;
  bool _disposed = false;

  int get pinCount => _pinCount;
  bool get isDisposed => _disposed;

  void pin() {
    if (_disposed) return;
    _pinCount++;
  }

  void unpin() {
    if (_pinCount > 0) _pinCount--;
    if (_evicted && _pinCount == 0 && !_disposed) {
      _scheduleDispose();
    }
  }

  void _markEvicted() {
    _evicted = true;
    if (_pinCount == 0 && !_disposed) {
      _scheduleDispose();
    }
  }

  void _scheduleDispose() {
    if (_disposed) return;
    _disposed = true;
    final img = vectorImage;
    try {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        img.dispose();
      });
    } catch (_) {
      img.dispose();
    }
  }
}

/// Bounded shared LRU cache managing:
/// 1. GPU texture uploads (`PixelVectorImage` → [FlutterVectorImageHandle]) for
///    [FlutterVectorCanvas] when drawing CPU-generated images or pattern tiles.
/// 2. Deduplicated platform-codec decoding (`Uint8List` → GPU or CPU pixels)
///    keyed by 64-bit content hash for `fastsvg` and `fastlottie` assets.
final class FlutterVectorImageCache {
  FlutterVectorImageCache({
    this.maxGpuBytes = 96 * 1024 * 1024,
    this.maxPixelBytes = 64 * 1024 * 1024,
    FlutterPlatformImageDecoder? decoder,
  }) : _decoder = decoder ?? const FlutterPlatformImageDecoder();

  /// Shared default cache used by [FlutterVectorCanvas] when none is provided.
  static final FlutterVectorImageCache instance = FlutterVectorImageCache();

  /// Maximum retained GPU RGBA payload in bytes (default 96 MiB).
  final int maxGpuBytes;

  /// Maximum retained CPU [PixelVectorImage] payload in bytes (default 64 MiB).
  final int maxPixelBytes;

  final FlutterPlatformImageDecoder _decoder;

  // GPU textures keyed by either `int` (PixelVectorImage.imageId) or `_EncodedKey`.
  final _gpuEntries = <Object, FlutterVectorImageHandle>{};
  final _gpuKeyByImage = Map<FlutterVectorImage, Object>.identity();
  final _pendingUploads = <int, List<_UploadWaiter>>{};
  final _pendingGpuDecodes = <_EncodedKey, Future<FlutterVectorImageHandle?>>{};
  int _currentGpuBytes = 0;

  // Decoded CPU pixels keyed by `_EncodedKey`.
  final _pixelEntries = <_EncodedKey, PixelVectorImage>{};
  final _pendingPixelDecodes = <_EncodedKey, Future<PixelVectorImage?>>{};
  int _currentPixelBytes = 0;
  int _epoch = 0;

  int get currentGpuBytes => _currentGpuBytes;
  int get currentPixelBytes => _currentPixelBytes;
  int get gpuEntryCount => _gpuEntries.length;
  int get pixelEntryCount => _pixelEntries.length;

  /// Synchronous GPU texture lookup for a [PixelVectorImage].
  FlutterVectorImageHandle? lookupGpu(PixelVectorImage image) {
    final key = image.imageId;
    final hit = _gpuEntries[key];
    if (hit != null && !hit.isDisposed) {
      if (_gpuEntries.length > 1) {
        _gpuEntries.remove(key);
        _gpuEntries[key] = hit;
      }
      return hit;
    }
    return null;
  }

  /// Promotes [image] to most-recently-used in the GPU LRU map when it belongs
  /// to this cache, preventing actively rendered textures from being evicted
  /// ahead of idle off-screen assets.
  void touchGpuImage(FlutterVectorImage image) {
    if (_gpuEntries.length <= 1) return;
    final key = _gpuKeyByImage[image];
    if (key == null) return;
    final hit = _gpuEntries[key];
    if (hit == null || hit.isDisposed) return;
    _gpuEntries.remove(key);
    _gpuEntries[key] = hit;
  }

  /// Synchronous lookup for an arbitrary caller-supplied GPU cache [key]
  /// (e.g. rendered `<pattern>` tile textures).
  FlutterVectorImageHandle? lookupByKey(Object key) {
    final hit = _gpuEntries[key];
    if (hit != null && !hit.isDisposed) {
      if (_gpuEntries.length > 1) {
        _gpuEntries.remove(key);
        _gpuEntries[key] = hit;
      }
      return hit;
    }
    return null;
  }

  /// Stores a caller-rendered GPU [FlutterVectorImage] under [key] inside the
  /// bounded LRU cache so it is reused across frames and safely disposed on
  /// eviction.
  FlutterVectorImageHandle putByKey(Object key, FlutterVectorImage image) {
    final handle = FlutterVectorImageHandle._(
      vectorImage: image,
      byteSize: image.byteSize,
    );
    _insertGpu(key, handle);
    return handle;
  }

  /// Returns a cached GPU handle synchronously if present, or triggers an
  /// asynchronous upload and invokes [onReady] when the texture is ready (or
  /// [onError] if upload fails or the cache is cleared while in-flight).
  FlutterVectorImageHandle? obtainGpu(
    PixelVectorImage image, {
    required void Function(FlutterVectorImageHandle handle) onReady,
    void Function(Object error, StackTrace stack)? onError,
  }) {
    final hit = lookupGpu(image);
    if (hit != null) return hit;

    final key = image.imageId;
    final waiter = _UploadWaiter(onReady, onError);
    final waiters = _pendingUploads[key];
    if (waiters != null) {
      waiters.add(waiter);
      return null;
    }
    final epoch = _epoch;
    _pendingUploads[key] = <_UploadWaiter>[waiter];
    FlutterPixelBridge.fromPixelVectorImage(image).then(
      (uiImage) {
        if (epoch != _epoch) {
          uiImage.dispose();
          return;
        }
        final listeners = _pendingUploads.remove(key);
        if (listeners == null) {
          uiImage.dispose();
          return;
        }
        final handle = FlutterVectorImageHandle._(
          vectorImage: FlutterVectorImage(
            uiImage,
            imageId: key,
            isOpaque: image.isOpaque,
          ),
          byteSize: image.byteSize,
        );
        _insertGpu(key, handle);
        for (final w in listeners) {
          w.onReady(handle);
        }
      },
      onError: (Object error, StackTrace stack) {
        if (epoch != _epoch) return;
        final listeners = _pendingUploads.remove(key);
        if (listeners == null) return;
        for (final w in listeners) {
          w.onError?.call(error, stack);
        }
      },
    );
    return null;
  }

  /// Pre-uploads [image] to GPU memory and resolves with its cached handle.
  Future<FlutterVectorImageHandle> prepareGpu(PixelVectorImage image) {
    final hit = lookupGpu(image);
    if (hit != null) return Future<FlutterVectorImageHandle>.value(hit);
    final completer = Completer<FlutterVectorImageHandle>();
    final syncHit = obtainGpu(
      image,
      onReady: (handle) {
        if (!completer.isCompleted) completer.complete(handle);
      },
      onError: (error, stack) {
        if (!completer.isCompleted) completer.completeError(error, stack);
      },
    );
    if (syncHit != null && !completer.isCompleted) {
      completer.complete(syncHit);
    }
    return completer.future;
  }

  /// Decodes encoded bytes (PNG/JPEG/WebP/GIF/BMP) via Flutter's native codec
  /// into a deduplicated, LRU-cached GPU [FlutterVectorImageHandle].
  Future<FlutterVectorImageHandle?> decodeGpu(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) {
    if (bytes.isEmpty) return Future<FlutterVectorImageHandle?>.value(null);
    final key = _EncodedKey.fromBytes(
      bytes,
      options.targetWidth,
      options.targetHeight,
      options.maxDimension,
      options.maxPixels,
    );
    final hit = _gpuEntries[key];
    if (hit != null && !hit.isDisposed) {
      if (_gpuEntries.length > 1) {
        _gpuEntries.remove(key);
        _gpuEntries[key] = hit;
      }
      return Future<FlutterVectorImageHandle?>.value(hit);
    }
    final inflight = _pendingGpuDecodes[key];
    if (inflight != null) return inflight;

    final epoch = _epoch;
    late final Future<FlutterVectorImageHandle?> future;
    future = _decoder
        .decode(bytes, options: options)
        .then((decoded) {
          if (epoch != _epoch) {
            decoded?.dispose();
            return null;
          }
          if (decoded == null) return null;
          final handle = FlutterVectorImageHandle._(
            vectorImage: decoded,
            byteSize: decoded.byteSize,
          );
          _insertGpu(key, handle);
          return handle;
        })
        .whenComplete(() {
          if (identical(_pendingGpuDecodes[key], future)) {
            _pendingGpuDecodes.remove(key);
          }
        });
    _pendingGpuDecodes[key] = future;
    return future;
  }

  /// Decodes encoded bytes into a deduplicated, Isolate-transferable CPU
  /// [PixelVectorImage] cached by content hash.
  Future<PixelVectorImage?> decodePixels(
    Uint8List bytes, {
    ImageDecodeOptions options = const ImageDecodeOptions(),
  }) {
    if (bytes.isEmpty) return Future<PixelVectorImage?>.value(null);
    final key = _EncodedKey.fromBytes(
      bytes,
      options.targetWidth,
      options.targetHeight,
      options.maxDimension,
      options.maxPixels,
    );
    final hit = _pixelEntries[key];
    if (hit != null) {
      if (_pixelEntries.length > 1) {
        _pixelEntries.remove(key);
        _pixelEntries[key] = hit;
      }
      return Future<PixelVectorImage?>.value(hit);
    }
    final inflight = _pendingPixelDecodes[key];
    if (inflight != null) return inflight;

    final epoch = _epoch;
    late final Future<PixelVectorImage?> future;
    future = _decoder
        .decodeToPixels(bytes, options: options)
        .then((px) {
          if (epoch != _epoch) return null;
          if (px == null) return null;
          _insertPixel(key, px);
          return px;
        })
        .whenComplete(() {
          if (identical(_pendingPixelDecodes[key], future)) {
            _pendingPixelDecodes.remove(key);
          }
        });
    _pendingPixelDecodes[key] = future;
    return future;
  }

  void _insertGpu(Object key, FlutterVectorImageHandle handle) {
    final prev = _gpuEntries.remove(key);
    if (prev != null) {
      _gpuKeyByImage.remove(prev.vectorImage);
      _currentGpuBytes -= prev.byteSize;
      prev._markEvicted();
    }
    _evictGpuIfNeeded(handle.byteSize);
    _gpuEntries[key] = handle;
    _gpuKeyByImage[handle.vectorImage] = key;
    _currentGpuBytes += handle.byteSize;
  }

  void _evictGpuIfNeeded(int incomingBytes) {
    if (maxGpuBytes <= 0) return;
    if (_currentGpuBytes + incomingBytes > maxGpuBytes) {
      final toEvict = <Object>[];
      var projected = _currentGpuBytes;
      for (final e in _gpuEntries.entries) {
        if (projected + incomingBytes <= maxGpuBytes) break;
        if (e.value.pinCount == 0) {
          toEvict.add(e.key);
          projected -= e.value.byteSize;
        }
      }
      for (final k in toEvict) {
        final removed = _gpuEntries.remove(k);
        if (removed != null) {
          _gpuKeyByImage.remove(removed.vectorImage);
          _currentGpuBytes -= removed.byteSize;
          removed._markEvicted();
        }
      }
    }
    final hardLimit = (maxGpuBytes * 3) ~/ 2;
    while (_gpuEntries.isNotEmpty &&
        _currentGpuBytes + incomingBytes > hardLimit) {
      final oldestKey = _gpuEntries.keys.first;
      final removed = _gpuEntries.remove(oldestKey);
      if (removed != null) {
        _gpuKeyByImage.remove(removed.vectorImage);
        _currentGpuBytes -= removed.byteSize;
        removed._markEvicted();
      }
    }
  }

  void _insertPixel(_EncodedKey key, PixelVectorImage image) {
    final prev = _pixelEntries.remove(key);
    if (prev != null) {
      _currentPixelBytes -= prev.byteSize;
    }
    if (maxPixelBytes > 0) {
      while (_pixelEntries.isNotEmpty &&
          _currentPixelBytes + image.byteSize > maxPixelBytes) {
        final oldestKey = _pixelEntries.keys.first;
        final removed = _pixelEntries.remove(oldestKey);
        if (removed != null) _currentPixelBytes -= removed.byteSize;
      }
    }
    _pixelEntries[key] = image;
    _currentPixelBytes += image.byteSize;
  }

  /// Evicts all cached GPU textures and CPU pixel buffers.
  void clear() {
    _epoch++;
    for (final handle in _gpuEntries.values) {
      handle._markEvicted();
    }
    _gpuEntries.clear();
    _gpuKeyByImage.clear();
    if (_pendingUploads.isNotEmpty) {
      final cancelled = _pendingUploads.values.toList(growable: false);
      _pendingUploads.clear();
      final err = StateError('FlutterVectorImageCache cleared');
      for (final waiters in cancelled) {
        for (final w in waiters) {
          w.onError?.call(err, StackTrace.empty);
        }
      }
    }
    _pendingGpuDecodes.clear();
    _currentGpuBytes = 0;

    _pixelEntries.clear();
    _pendingPixelDecodes.clear();
    _currentPixelBytes = 0;
  }
}

final class _UploadWaiter {
  const _UploadWaiter(this.onReady, this.onError);

  final void Function(FlutterVectorImageHandle handle) onReady;
  final void Function(Object error, StackTrace stack)? onError;
}

final class _EncodedKey {
  const _EncodedKey(
    this.hashLo,
    this.hashHi,
    this.length,
    this.targetW,
    this.targetH,
    this.maxDimension,
    this.maxPixels,
  );

  @pragma('vm:prefer-inline')
  static int _mul32(int a, int b) {
    final u = a & 0xFFFFFFFF;
    final lo = (u & 0xFFFF) * b;
    final hi = ((u >>> 16) * b) & 0xFFFF;
    return (lo + (hi << 16)) & 0xFFFFFFFF;
  }

  factory _EncodedKey.fromBytes(
    Uint8List bytes,
    int? targetW,
    int? targetH,
    int maxDimension,
    int maxPixels,
  ) {
    // Dual 32-bit FNV-1a (JS-safe 64-bit fingerprint via 16-bit split multiply).
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    final len = bytes.length;
    for (var i = 0; i < len; i++) {
      final b = bytes[i];
      h1 = _mul32(h1 ^ b, 0x01000193);
      h2 = (_mul32(h2 ^ b, 0x85ebca6b) ^ (h1 >>> 13)) & 0xFFFFFFFF;
    }
    return _EncodedKey(h1, h2, len, targetW, targetH, maxDimension, maxPixels);
  }

  final int hashLo;
  final int hashHi;
  final int length;
  final int? targetW;
  final int? targetH;
  final int maxDimension;
  final int maxPixels;

  @override
  bool operator ==(Object other) =>
      other is _EncodedKey &&
      hashLo == other.hashLo &&
      hashHi == other.hashHi &&
      length == other.length &&
      targetW == other.targetW &&
      targetH == other.targetH &&
      maxDimension == other.maxDimension &&
      maxPixels == other.maxPixels;

  @override
  int get hashCode => Object.hash(
    hashLo,
    hashHi,
    length,
    targetW,
    targetH,
    maxDimension,
    maxPixels,
  );
}
