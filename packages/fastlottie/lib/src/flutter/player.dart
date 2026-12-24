import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fastlottie_core/cache.dart' show formatBitstreamEntryKey;
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/playback.dart';
import 'package:fastlottie_core/workers.dart'
    show
        isFlutterTestEnvironment,
        isSharedNativeCacheSupported,
        nativeSurfaceClose,
        nativeSurfaceHostCreate,
        nativeSurfaceHostDispose,
        nativeSurfaceHostIsAttached,
        nativeSurfaceHostRingSlots,
        nativeSurfaceHostTrimPool,
        nativeSurfaceRegister;
import 'package:fastvector/kernels.dart' show fastlottieTelemetryEnabled;
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'android_surface_ffi_stub.dart'
    if (dart.library.ffi) 'android_surface_ffi_io.dart';
import 'composition.dart';
import 'worker_assets.dart';

part 'hardware_surface_bridge.dart';
part 'picture_cache.dart';
part 'raster_cache.dart';
part 'raster_coordinator.dart';

void _checkPositiveFinite(num value, String name) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(
      value,
      name,
      'Must be finite and greater than zero',
    );
  }
}

void _checkResolutionScale(double scale) {
  _checkPositiveFinite(scale, 'resolutionScale');
  if (scale > 1) {
    throw RangeError.value(scale, 'resolutionScale', 'Must be at most 1');
  }
}

/// Per-player frame cache limits. Pictures retain vectors, not raster pixels.
///
/// {@category Choosing a Mode}
@immutable
class FastLottieCache {
  /// Creates per-player vector picture limits.
  const FastLottieCache({
    this.maximumFrames = 120,
    this.maximumCommands = 100000,
  }) : assert(maximumFrames >= 0),
       assert(maximumCommands >= 0);

  /// Disables retention of vector pictures.
  static const none = FastLottieCache(maximumFrames: 0, maximumCommands: 0);

  /// Retains each distinct source sample as a resolution-independent [ui.Picture]
  /// display list without frame or command-count eviction.
  static const unbounded = FastLottieCache(
    maximumFrames: 1 << 20,
    maximumCommands: 1 << 30,
  );

  /// Maximum number of retained vector pictures.
  final int maximumFrames;

  /// Scene-complexity budget; this is not a native byte count.
  final int maximumCommands;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastLottieCache &&
          other.runtimeType == runtimeType &&
          other.maximumFrames == maximumFrames &&
          other.maximumCommands == maximumCommands;

  @override
  int get hashCode => Object.hash(runtimeType, maximumFrames, maximumCommands);
}

/// Paints a temporary fallback while a shared raster frame is unavailable.
typedef FastLottieFallbackPainter = void Function(Canvas canvas, Rect target);

/// Chooses a renderer and groups its cache settings for [FastLottie] and
/// [FastLottiePlayer].
///
/// {@category Choosing a Mode}
@immutable
sealed class FastLottieRenderMode {
  const FastLottieRenderMode._();

  /// Renders frames off the UI thread using [cache], or the default shared
  /// raster cache when [cache] is omitted.
  const factory FastLottieRenderMode.raster({
    FastLottieRasterCache? cache,
    double? resolutionScale,
    double? maximumFrameRate,
  }) = _RasterRenderMode;

  /// Draws vector frames directly on the Flutter [Canvas], with optional
  /// per-player [cache], shared [pictureCache], and authored-FPS sampling
  /// ([useFrameRate]).
  const factory FastLottieRenderMode.vector({
    FastLottieCache cache,
    FastLottiePictureCache? pictureCache,
    bool useFrameRate,
  }) = _VectorRenderMode;

  /// Holds the first source frame using [cache], or the default shared raster
  /// cache when [cache] is omitted.
  const factory FastLottieRenderMode.poster({
    FastLottieRasterCache? cache,
    double? resolutionScale,
  }) = _PosterRenderMode;

  /// Whether this render mode draws directly on the Flutter vector [Canvas].
  bool get isVector => this is _VectorRenderMode;
}

final class _RasterRenderMode extends FastLottieRenderMode {
  const _RasterRenderMode({
    this.cache,
    this.resolutionScale,
    this.maximumFrameRate,
  }) : super._();

  final FastLottieRasterCache? cache;
  final double? resolutionScale;
  final double? maximumFrameRate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _RasterRenderMode &&
          identical(other.cache, cache) &&
          other.resolutionScale == resolutionScale &&
          other.maximumFrameRate == maximumFrameRate;

  @override
  int get hashCode =>
      Object.hash(runtimeType, cache, resolutionScale, maximumFrameRate);
}

final class _VectorRenderMode extends FastLottieRenderMode {
  const _VectorRenderMode({
    this.cache = const FastLottieCache(),
    this.pictureCache,
    this.useFrameRate = true,
  }) : super._();

  final FastLottieCache cache;
  final FastLottiePictureCache? pictureCache;
  final bool useFrameRate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _VectorRenderMode &&
          other.cache == cache &&
          identical(other.pictureCache, pictureCache) &&
          other.useFrameRate == useFrameRate;

  @override
  int get hashCode =>
      Object.hash(runtimeType, cache, pictureCache, useFrameRate);
}

final class _PosterRenderMode extends FastLottieRenderMode {
  const _PosterRenderMode({this.cache, this.resolutionScale}) : super._();

  final FastLottieRasterCache? cache;
  final double? resolutionScale;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _PosterRenderMode &&
          identical(other.cache, cache) &&
          other.resolutionScale == resolutionScale;

  @override
  int get hashCode => Object.hash(runtimeType, cache, resolutionScale);
}

extension FastLottieRenderModeInternal on FastLottieRenderMode {
  bool get isPoster => this is _PosterRenderMode;

  bool get effectiveUseFrameRate => switch (this) {
    _VectorRenderMode(:final useFrameRate) => useFrameRate,
    _ => true,
  };

  FastLottieRenderMode asPoster() => switch (this) {
    _RasterRenderMode(:final cache, :final resolutionScale) =>
      FastLottieRenderMode.poster(
        cache: cache,
        resolutionScale: resolutionScale,
      ),
    _ => this,
  };
}

/// Stateful renderer; do not share a player between simultaneous animations.
/// Call [dispose] when its owner is removed.
///
/// Defaults to [FastLottieRenderMode.vector]. Passing
/// [FastLottieRenderMode.raster] or [FastLottieRenderMode.poster] without an
/// explicit `cache` acquires the default shared raster cache and releases it
/// when [dispose] is called.
///
/// {@category Choosing a Mode}
class FastLottiePlayer extends ChangeNotifier {
  /// Creates independent playback state for [composition].
  FastLottiePlayer(
    this.composition, {
    this.mode = const FastLottieRenderMode.vector(),
  }) {
    switch (mode) {
      case _VectorRenderMode(:final cache, :final pictureCache):
        RangeError.checkNotNegative(cache.maximumFrames, 'cache.maximumFrames');
        RangeError.checkNotNegative(
          cache.maximumCommands,
          'cache.maximumCommands',
        );
        this.cache = cache;
        this.pictureCache = pictureCache;
        rasterCache = null;
        resolutionScale = null;
        maximumFrameRate = null;
      case _RasterRenderMode(
        :final cache,
        :final resolutionScale,
        :final maximumFrameRate,
      ):
        if (resolutionScale != null) _checkResolutionScale(resolutionScale);
        if (maximumFrameRate != null) {
          _checkPositiveFinite(maximumFrameRate, 'maximumFrameRate');
        }
        this.cache = const FastLottieCache();
        pictureCache = null;
        this.resolutionScale = resolutionScale;
        this.maximumFrameRate = maximumFrameRate;
        if (cache != null) {
          rasterCache = cache;
        } else {
          rasterCache = DefaultRasterCacheScope.acquire();
          _ownsDefaultRaster = true;
        }
      case _PosterRenderMode(:final cache, :final resolutionScale):
        if (resolutionScale != null) _checkResolutionScale(resolutionScale);
        this.cache = const FastLottieCache();
        pictureCache = null;
        this.resolutionScale = resolutionScale;
        maximumFrameRate = null;
        if (cache != null) {
          rasterCache = cache;
        } else {
          rasterCache = DefaultRasterCacheScope.acquire();
          _ownsDefaultRaster = true;
        }
    }
  }

  /// Shared compiled model rendered by this player.
  final FastLottieComposition composition;

  /// Renderer and cache configuration for this player.
  final FastLottieRenderMode mode;

  /// Limits for this player's vector picture cache.
  late final FastLottieCache cache;

  /// Optional caller-owned vector picture cache shared across players.
  late final FastLottiePictureCache? pictureCache;

  /// Shared raster cache used by this player, or null in vector mode.
  late final FastLottieRasterCache? rasterCache;

  /// Whether shared raster playback holds only the first source frame.
  bool get isPoster => mode is _PosterRenderMode;

  /// Per-player physical resolution override; null uses the shared cache setting.
  late final double? resolutionScale;

  /// Per-player sample rate cap; null uses the shared cache setting.
  late final double? maximumFrameRate;

  bool _ownsDefaultRaster = false;

  _RasterEntry? _rasterEntry;
  _PictureEntry? _pictureEntry;
  (Size, int)? _rasterRejectedKey;
  int _rasterRejectedGeneration = -1;
  void _rasterReady() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _rasterInvalidated(_RasterEntry entry) {
    if (_rasterEntry == entry) {
      _rasterEntry = null;
      if (!_disposed) notifyListeners();
    }
  }

  RasterScene? _sceneState;
  RasterScene get _scene => _sceneState ??= composition.takeScene();
  @visibleForTesting
  /// Whether this player has constructed its mutable vector scene.
  bool get debugHasScene => _sceneState != null;
  final _pictures = <double, ui.Picture>{};
  bool _disposed = false;

  /// Whether this player has been disposed.
  bool get isDisposed => _disposed;
  int _hits = 0, _misses = 0;
  List<ui.Image>? _rasterFrames;
  Size? _rasterSize;
  int _rasterGeneration = 0;
  List<VoidCallback>? _prewarmCancels;
  final _rasterPaint = Paint()..filterQuality = FilterQuality.none;

  void _completePrewarmWaiters() {
    final cancels = _prewarmCancels;
    if (cancels == null || cancels.isEmpty) return;
    _prewarmCancels = null;
    for (final cancel in cancels.toList(growable: false)) {
      cancel();
    }
  }

  // Memoized layout bounds keyed by destination size (scroll-invariant so
  // ListView/GridView offsets without RepaintBoundary never recompute fit).
  Size? _layoutDestinationSize;
  BoxFit? _layoutFit;
  Alignment? _layoutAlignment;
  double? _layoutDpr;
  double? _layoutScale;
  late FittedSizes _layoutFitted;
  late Rect _layoutSource;
  late Rect _layoutTargetLocal;
  Size? _layoutPixels;

  /// Allocated raster resolution in physical pixels, or null before preparation/admission.
  Size? get rasterSize {
    final frames = _rasterFrames;
    if (frames != null) {
      return Size(
        frames.first.width.toDouble(),
        frames.first.height.toDouble(),
      );
    }
    final entry = _rasterEntry;
    if (entry != null && !entry.retired) return entry.key.$2;
    return null;
  }

  /// Retained raster payload bytes, excluding engine and GPU overhead.
  int get rasterBytes {
    final frames = _rasterFrames;
    if (frames != null) {
      return frames.length * frames.first.width * frames.first.height * 4;
    }
    final entry = _rasterEntry;
    if (entry != null && !entry.retired) {
      return (entry.rendering?.byteSize ?? 0) +
          (entry.background?.byteSize ?? 0) +
          entry.parkedBytes +
          entry.surfaceBytes;
    }
    return 0;
  }

  /// Pre-render a full loop for a [width] × [height] logical viewport.
  /// Consecutive samples proven unchanged share one image and budget slot.
  /// Physical dimensions are ceil(logical dimensions × [devicePixelRatio]).
  /// Pass the current view's DPR and prepare again if it or the viewport changes.
  /// The default DPR of 1 preserves calls specifying physical pixels directly.
  /// Throws before allocating if the RGBA payload exceeds [maximumBytes].
  /// This trades startup work and memory for the cheapest repeated playback.
  /// GPU/engine overhead is additional to this RGBA payload budget.
  ///
  /// When [fitBudget] is true and the requested size exceeds [maximumBytes],
  /// resolution is proportionally scaled down to fit inside [maximumBytes]
  /// instead of throwing [ArgumentError] (useful on 3× DPR mobile displays).
  Future<void> prepareRaster({
    required num width,
    required num height,
    double devicePixelRatio = 1,
    int maximumBytes = 32 * 1024 * 1024,
    bool fitBudget = false,
  }) async {
    if (_disposed) throw StateError('FastLottiePlayer has been disposed');
    _checkPositiveFinite(width, 'width');
    _checkPositiveFinite(height, 'height');
    _checkPositiveFinite(devicePixelRatio, 'devicePixelRatio');
    RangeError.checkNotNegative(maximumBytes, 'maximumBytes');
    var contentSize = Size(width * devicePixelRatio, height * devicePixelRatio);
    if (!contentSize.isFinite || contentSize.isEmpty) {
      final invalidWidth =
          !contentSize.width.isFinite || contentSize.width <= 0;
      throw ArgumentError.value(
        invalidWidth ? width : height,
        invalidWidth ? 'width' : 'height',
        'Must be positive and finite after scaling by devicePixelRatio ($devicePixelRatio)',
      );
    }
    var pixelWidth = contentSize.width.ceil();
    var pixelHeight = contentSize.height.ceil();
    final count = composition.retainedFrameCount;
    // Divide before multiplying so an oversized request cannot wrap an int.
    if (pixelWidth > maximumBytes ~/ 4 ~/ count ~/ pixelHeight) {
      if (!fitBudget || maximumBytes < 4 * count) {
        throw ArgumentError.value(
          maximumBytes,
          'maximumBytes',
          'Too small for $count RGBA frames at $pixelWidth × $pixelHeight pixels',
        );
      }
      final maxPixelsPerFrame = maximumBytes ~/ (4 * count);
      final scale = math.sqrt(maxPixelsPerFrame / (pixelWidth * pixelHeight));
      contentSize = Size(
        math.max(1.0, (contentSize.width * scale).floorToDouble()),
        math.max(1.0, (contentSize.height * scale).floorToDouble()),
      );
      pixelWidth = contentSize.width.ceil();
      pixelHeight = contentSize.height.ceil();
      while (pixelWidth > maximumBytes ~/ 4 ~/ count ~/ pixelHeight &&
          (pixelWidth > 1 || pixelHeight > 1)) {
        if (pixelWidth >= pixelHeight && pixelWidth > 1) {
          pixelWidth--;
        } else if (pixelHeight > 1) {
          pixelHeight--;
        }
      }
      contentSize = Size(pixelWidth.toDouble(), pixelHeight.toDouble());
    }
    final generation = ++_rasterGeneration;
    if (composition.hasImages) {
      await composition.prepareImages();
      if (_disposed || generation != _rasterGeneration) {
        throw StateError('Raster preparation cancelled');
      }
    }
    final images = <ui.Image>[];
    final scene = composition.sceneTemplate.fork();
    try {
      final frames = composition.quantizedFrameCount;
      for (var i = 0; i < frames && images.length < count; i++) {
        if (composition.frameSlot(i) < images.length) continue;
        if (_disposed || generation != _rasterGeneration) {
          throw StateError('Raster preparation cancelled');
        }
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..scale(
            contentSize.width / composition.width,
            contentSize.height / composition.height,
          );
        final vecCanvas = FlutterVectorCanvas(
          canvas,
          onImagePending: _onImagePending,
        );
        scene.draw(vecCanvas, composition.startFrame + i);
        vecCanvas.dispose();
        final picture = recorder.endRecording();
        try {
          images.add(await picture.toImage(pixelWidth, pixelHeight));
        } finally {
          picture.dispose();
        }
      }
      if (_disposed || generation != _rasterGeneration) {
        throw StateError('Raster preparation cancelled');
      }
      for (final image in _rasterFrames ?? <ui.Image>[]) {
        image.dispose();
      }
      _rasterFrames = List.of(images);
      rasterCache?._release(this);
      pictureCache?._release(this);
      // Keep the exact content extent separate from integer image allocation.
      // Fractional DPR/size can leave a padded final pixel; don't stretch it.
      _rasterSize = contentSize;
      images.clear();
      for (final picture in _pictures.values) {
        picture.dispose();
      }
      _pictures.clear();
      _sceneState = null;
      if (!_disposed) {
        notifyListeners();
      }
    } finally {
      scene.dispose();
      for (final image in images) {
        image.dispose();
      }
    }
  }

  /// Number of retained vector pictures.
  int get cachedFrames => _pictureEntry?.pictures.length ?? _pictures.length;

  /// Cumulative hits in this player's picture or prepared raster cache.
  int get cacheHits => _hits;

  /// Cumulative vector draws without a retained picture.
  int get cacheMisses => _misses;

  /// Estimated vector command count across retained pictures.
  int get estimatedCachedCommands =>
      cachedFrames == 0 ? 0 : cachedFrames * composition.sceneTemplate.commands;

  // Shared by drawing and repaint filtering so a 60 Hz controller driving a
  // 30 FPS raster cache cannot repaint the same image twice per sample.
  double _relativeSample(double progress, bool useFrameRate) {
    final span = composition.endFrame - composition.startFrame;
    final relative = (progress.clamp(0.0, 1.0) * span)
        .clamp(0.0, composition.lastRelativeFrame)
        .toDouble();
    final shared = rasterCache;
    if (shared != null && isPoster) return 0;
    if (!useFrameRate) return relative;
    if (shared != null && _rasterFrames == null) {
      final step = shared._step(composition, maximumFrameRate);
      return (relative / step + 1e-7).floor() * step;
    }
    // Keep repaint keys in source time, even when prepareRaster or
    // clearCache changes the storage layout during playback.
    final index = composition.quantizeFrame(relative);
    if (index == 0 || (_rasterFrames == null && cache.maximumFrames == 0)) {
      return index.toDouble();
    }
    return composition.canonicalFrame(index).toDouble();
  }

  /// Paint progress in `[0, 1]`. By default, quantize to the composition frame rate.
  /// Set [useFrameRate] false for subframe rendering (subframes are not cached).
  /// With [requestRaster] false, shared playback uses available raster frames
  /// or paints [coldFallback] without requesting new raster work.
  void draw(
    Canvas canvas,
    Rect destination,
    double progress, {
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    bool useFrameRate = true,
    double devicePixelRatio = 1,
    FilterQuality? filterQuality,
    FastLottieFallbackPainter? coldFallback,
    bool requestRaster = true,
  }) {
    if (_disposed) throw StateError('FastLottiePlayer has been disposed');
    if (!progress.isFinite) throw ArgumentError.value(progress, 'progress');
    if (destination.isEmpty) return;
    final c = composition;
    // op is exclusive; progress=1 displays the last source frame.
    final rasterRelative = _relativeSample(progress, useFrameRate);
    final relative = useFrameRate
        ? rasterRelative.floorToDouble()
        : rasterRelative;
    final shared = rasterCache;
    final frame = c.startFrame + relative;
    final FittedSizes fitted;
    final Rect source;
    final Rect targetLocal;
    if (_layoutDestinationSize == destination.size &&
        _layoutFit == fit &&
        _layoutAlignment == alignment) {
      fitted = _layoutFitted;
      source = _layoutSource;
      targetLocal = _layoutTargetLocal;
    } else {
      fitted = _layoutFitted = applyBoxFit(fit, c.size, destination.size);
      source = _layoutSource = alignment.inscribe(
        fitted.source,
        Offset.zero & c.size,
      );
      targetLocal = _layoutTargetLocal = alignment.inscribe(
        fitted.destination,
        Offset.zero & destination.size,
      );
      _layoutDestinationSize = destination.size;
      _layoutFit = fit;
      _layoutAlignment = alignment;
      _layoutPixels = null;
    }
    final target = (destination.left == 0 && destination.top == 0)
        ? targetLocal
        : targetLocal.shift(destination.topLeft);
    final raster = _rasterFrames;
    if (raster != null && useFrameRate) {
      // Prepared images use compact slots, independent of source indices.
      final index = c.frameSlot(relative.toInt());
      final sx = _rasterSize!.width / c.width,
          sy = _rasterSize!.height / c.height;
      canvas.drawImageRect(
        raster[index],
        Rect.fromLTRB(
          source.left * sx,
          source.top * sy,
          source.right * sx,
          source.bottom * sy,
        ),
        target,
        _rasterPaint,
      );
      _hits++;
      return;
    }
    if (shared != null && useFrameRate) {
      _checkPositiveFinite(devicePixelRatio, 'devicePixelRatio');
      final scale = resolutionScale ?? shared.resolutionScale;
      final Size pixels;
      if (_layoutPixels != null &&
          _layoutDpr == devicePixelRatio &&
          _layoutScale == scale) {
        pixels = _layoutPixels!;
      } else {
        pixels = _layoutPixels = Size(
          c.width * target.width / source.width * devicePixelRatio * scale,
          c.height * target.height / source.height * devicePixelRatio * scale,
        );
        _layoutDpr = devicePixelRatio;
        _layoutScale = scale;
      }
      final (strip, entry, slot) = shared._lookup(
        this,
        pixels,
        rasterRelative,
        requestRaster: requestRaster,
      );
      if (strip != null) {
        final image = strip.image;
        if (image == null || strip.isEmpty) {
          _sceneState = null;
          composition.discardPreparedScene();
          return;
        }
        final pw = entry?.key.$2.width ?? image.width.toDouble();
        final ph = entry?.key.$2.height ?? image.height.toDouble();
        final sx = pw / c.width;
        final sy = ph / c.height;
        final physLeft = source.left * sx;
        final physTop = source.top * sy;
        final physRight = source.right * sx;
        final physBottom = source.bottom * sy;
        final visLeft = math.max(physLeft, strip.cropX.toDouble());
        final visTop = math.max(physTop, strip.cropY.toDouble());
        final visRight = math.min(
          physRight,
          (strip.cropX + strip.cropW).toDouble(),
        );
        final visBottom = math.min(
          physBottom,
          (strip.cropY + strip.cropH).toDouble(),
        );
        if (visRight <= visLeft || visBottom <= visTop) {
          _sceneState = null;
          composition.discardPreparedScene();
          return;
        }
        final slotOffsetY = strip.slotOffsetY(slot);
        final Rect dstRect;
        if (visLeft == physLeft &&
            visTop == physTop &&
            visRight == physRight &&
            visBottom == physBottom) {
          dstRect = target;
        } else {
          final invPhysW = target.width / (physRight - physLeft);
          final invPhysH = target.height / (physBottom - physTop);
          dstRect = Rect.fromLTRB(
            target.left + (visLeft - physLeft) * invPhysW,
            target.top + (visTop - physTop) * invPhysH,
            target.left + (visRight - physLeft) * invPhysW,
            target.top + (visBottom - physTop) * invPhysH,
          );
        }
        try {
          canvas.drawImageRect(
            image,
            Rect.fromLTRB(
              visLeft - strip.cropX,
              slotOffsetY + (visTop - strip.cropY),
              visRight - strip.cropX,
              slotOffsetY + (visBottom - strip.cropY),
            ),
            dstRect,
            shared._paintForScale(scale, filterQuality),
          );
          _sceneState = null;
          composition.discardPreparedScene();
          return;
        } catch (error) {
          shared._onDrawImageError(this, error);
        }
      } else if (coldFallback != null) {
        coldFallback(canvas, target);
        return;
      } else if (!requestRaster || !shared.allowUiVectorFallback) {
        return;
      }
    }
    canvas.save();
    if (fitted.source != c.size) canvas.clipRect(destination);
    canvas.translate(target.left, target.top);
    canvas.scale(target.width / source.width, target.height / source.height);
    canvas.translate(-source.left, -source.top);
    final imagesPending = c.hasImages && c.hasUnpreparedVectorImages;
    if (imagesPending) {
      _requestImagePrepare();
    }
    final key = c.isStatic ? c.startFrame : frame;
    final sharedPictures = pictureCache;
    if (useFrameRate &&
        shared == null &&
        sharedPictures != null &&
        !sharedPictures.isDisposed &&
        cache.maximumFrames > 0) {
      final commandsPerFrame = c.sceneTemplate.commands;
      final capacity = math.min(
        cache.maximumFrames,
        cache.maximumCommands ~/ commandsPerFrame,
      );
      final loopFits =
          !sharedPictures.bypassOversizedLoops ||
          c.quantizedFrameCount <= capacity ||
          (capacity > 0 && c.retainedFrameCount <= capacity);
      var entry = _pictureEntry;
      if (entry == null || entry.retired) {
        entry = _pictureEntry = sharedPictures._acquire(
          this,
          c.contentKey,
          commandsPerFrame,
        );
      }
      var picture = sharedPictures._lookup(entry, key);
      if (picture != null) {
        _hits++;
        canvas.drawPicture(picture);
      } else if (!loopFits) {
        _misses++;
        // Oversized loop: avoid full-loop LRU thrashing, but still share a
        // 1–2 frame active picture across simultaneous players (e.g. reaction
        // walls, scrolling lists) and repeated 90/120 Hz scroll repaints.
        final sharedUsers = entry.users.length > 1;
        if (entry.lastDirectFrame == key) {
          entry.directFrameRepeats++;
        } else {
          entry.lastDirectFrame = key;
          entry.directFrameRepeats = 0;
        }
        final shouldCacheSingleUser =
            entry.directFrameRepeats >= 2 ||
            (entry.directFrameRepeats == 1 && c.frameRate <= 45);
        if ((sharedUsers || shouldCacheSingleUser) &&
            commandsPerFrame <= cache.maximumCommands) {
          final recorder = ui.PictureRecorder();
          final vecCanvas = FlutterVectorCanvas(
            Canvas(recorder),
            onImagePending: _onImagePending,
          );
          _scene.draw(vecCanvas, frame);
          final hadPending = imagesPending || vecCanvas.hadPendingImage;
          vecCanvas.dispose();
          picture = recorder.endRecording();
          if (hadPending) {
            canvas.drawPicture(picture);
            picture.dispose();
          } else {
            sharedPictures._storeActive(
              entry,
              key,
              picture,
              maxFrames: sharedUsers ? 2 : 1,
            );
            canvas.drawPicture(picture);
          }
        } else {
          final vecCanvas = FlutterVectorCanvas(
            canvas,
            onImagePending: _onImagePending,
          );
          _scene.draw(vecCanvas, frame);
          vecCanvas.dispose();
        }
      } else {
        _misses++;
        if (commandsPerFrame <= cache.maximumCommands) {
          final recorder = ui.PictureRecorder();
          final vecCanvas = FlutterVectorCanvas(
            Canvas(recorder),
            onImagePending: _onImagePending,
          );
          _scene.draw(vecCanvas, frame);
          final hadPending = imagesPending || vecCanvas.hadPendingImage;
          vecCanvas.dispose();
          picture = recorder.endRecording();
          if (hadPending) {
            canvas.drawPicture(picture);
            picture.dispose();
          } else {
            sharedPictures._store(entry, key, picture, cache);
            canvas.drawPicture(picture);
          }
        } else {
          final vecCanvas = FlutterVectorCanvas(
            canvas,
            onImagePending: _onImagePending,
          );
          _scene.draw(vecCanvas, frame);
          vecCanvas.dispose();
        }
      }
      canvas.restore();
      return;
    }
    var picture = _pictures.remove(key);
    if (picture != null) {
      _hits++;
      _pictures[key] = picture;
      canvas.drawPicture(picture);
    } else {
      _misses++;
      // Only a transferred player already owns a scene before its first
      // private miss. Wait one draw before recording a possibly transient
      // style. Shared preset caches have already been handled above.
      if (useFrameRate &&
          shared == null &&
          cache.maximumFrames > 0 &&
          (_misses != 1 || _sceneState == null) &&
          _scene.commands <= cache.maximumCommands) {
        final recorder = ui.PictureRecorder();
        final vecCanvas = FlutterVectorCanvas(
          Canvas(recorder),
          onImagePending: _onImagePending,
        );
        _scene.draw(vecCanvas, frame);
        final hadPending = imagesPending || vecCanvas.hadPendingImage;
        vecCanvas.dispose();
        picture = recorder.endRecording();
        if (hadPending) {
          canvas.drawPicture(picture);
          picture.dispose();
        } else {
          _pictures[key] = picture;
          while (_pictures.length > cache.maximumFrames ||
              estimatedCachedCommands > cache.maximumCommands) {
            _pictures.remove(_pictures.keys.first)!.dispose();
          }
          canvas.drawPicture(picture);
        }
      } else {
        final vecCanvas = FlutterVectorCanvas(
          canvas,
          onImagePending: _onImagePending,
        );
        _scene.draw(vecCanvas, frame);
        vecCanvas.dispose();
      }
    }
    canvas.restore();
  }

  bool _preparingImages = false;

  void _requestImagePrepare() {
    if (_preparingImages || _disposed) return;
    _preparingImages = true;
    unawaited(
      composition.prepareImages().whenComplete(() {
        _preparingImages = false;
        if (!_disposed) {
          notifyListeners();
        }
      }),
    );
  }

  void _onImagePending(Object _) {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Resolves or initializes a zero-copy Android HardwareBuffer surface texture
  /// for direct compositing via `TextureLayer` in `_RenderFastLottie`.
  ///
  /// Returns `(textureId, targetLocal, filterQuality)` once the surface has
  /// presented its initial frame, or `null` when hardware surfaces are disabled,
  /// unsupported, cropped by `BoxFit`, or still initializing.
  ({int textureId, Rect targetLocal, FilterQuality filterQuality})?
  resolveHardwareSurface({
    required Size destinationSize,
    required double progress,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    bool useFrameRate = true,
    double devicePixelRatio = 1,
    FilterQuality? filterQuality,
  }) {
    final shared = rasterCache;
    if (_disposed ||
        shared == null ||
        !shared.useHardwareSurfaces ||
        !_HardwareSurfaceBridge.isSupported ||
        !shared.enabled ||
        isPoster ||
        composition.isStatic ||
        destinationSize.isEmpty ||
        !destinationSize.isFinite ||
        composition.size.isEmpty) {
      return null;
    }
    final c = composition;
    if (_layoutDestinationSize != destinationSize ||
        _layoutFit != fit ||
        _layoutAlignment != alignment) {
      _layoutDestinationSize = destinationSize;
      _layoutFit = fit;
      _layoutAlignment = alignment;
      _layoutFitted = applyBoxFit(fit, c.size, destinationSize);
      _layoutSource = alignment.inscribe(
        _layoutFitted.source,
        Offset.zero & c.size,
      );
      _layoutTargetLocal = alignment.inscribe(
        _layoutFitted.destination,
        Offset.zero & destinationSize,
      );
      _layoutPixels = null;
    }
    // Fall back to Canvas draw when BoxFit crops the composition (e.g. cover).
    if (_layoutFitted.source != c.size) return null;

    final scale = resolutionScale ?? shared.resolutionScale;
    final Size pixels;
    if (_layoutPixels != null &&
        _layoutDpr == devicePixelRatio &&
        _layoutScale == scale) {
      pixels = _layoutPixels!;
    } else {
      pixels = _layoutPixels = Size(
        c.width *
            _layoutTargetLocal.width /
            _layoutSource.width *
            devicePixelRatio *
            scale,
        c.height *
            _layoutTargetLocal.height /
            _layoutSource.height *
            devicePixelRatio *
            scale,
      );
      _layoutDpr = devicePixelRatio;
      _layoutScale = scale;
    }

    final rasterRelative = isPoster || c.isStatic
        ? 0.0
        : _relativeSample(progress, useFrameRate);
    final textureId = shared._coordinator.lookupOrStartHardwareSurface(
      this,
      pixels,
      rasterRelative,
    );
    if (textureId == null) return null;
    _sceneState = null;
    c.discardPreparedScene();
    return (
      textureId: textureId,
      targetLocal: _layoutTargetLocal,
      filterQuality:
          filterQuality ?? (scale < 1 ? FilterQuality.low : FilterQuality.low),
    );
  }

  /// Dispatches the next authored frame directly to the entry's bound hardware
  /// surface without repainting the Flutter widget layer tree.
  bool advanceHardwareSurface(double progress, bool useFrameRate) {
    final shared = rasterCache;
    final entry = _rasterEntry;
    if (_disposed ||
        shared == null ||
        entry == null ||
        entry.retired ||
        !entry.surfaceHasFrame ||
        entry.surfaceHandle == 0) {
      return false;
    }
    final rasterRelative = isPoster || composition.isStatic
        ? 0.0
        : _relativeSample(progress, useFrameRate);
    return shared._coordinator.advanceHardwareSurface(entry, rasterRelative);
  }

  /// Whether this player currently has a hardware surface initialization
  /// pending (used to suppress throwaway `ui.Image` strip uploads on frame 0).
  bool get hasPendingHardwareSurface {
    final entry = _rasterEntry;
    return entry != null &&
        !entry.retired &&
        entry.useHardwareSurface &&
        entry.surfaceCreating;
  }

  /// Whether this player prefers compositing via an Android hardware surface.
  bool get prefersHardwareSurface {
    final shared = rasterCache;
    if (_disposed ||
        shared == null ||
        !shared.isHardwareSurfaceActive ||
        isPoster ||
        composition.isStatic) {
      return false;
    }
    final entry = _rasterEntry;
    if (entry != null && !entry.retired) {
      return entry.useHardwareSurface && !entry.surfaceFailed;
    }
    return true;
  }

  /// Dispatches an asynchronous request to prepare the initial raster frame
  /// before this player is painted on screen.
  void prewarm({
    Size? destinationSize,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    double? devicePixelRatio,
  }) {
    final shared = rasterCache;
    if (shared == null || !shared.enabled || _disposed) return;
    final dpr = devicePixelRatio ?? 1.0;
    _checkPositiveFinite(dpr, 'devicePixelRatio');
    final scale = resolutionScale ?? shared.resolutionScale;
    final dest = destinationSize ?? composition.size;
    if (!dest.isFinite || dest.isEmpty || composition.size.isEmpty) return;
    final fitted = applyBoxFit(fit, composition.size, dest);
    final target = alignment.inscribe(fitted.destination, Offset.zero & dest);
    final source = alignment.inscribe(
      fitted.source,
      Offset.zero & composition.size,
    );
    if (source.width <= 0 || source.height <= 0 || target.isEmpty) return;
    final pixels = Size(
      composition.width * target.width / source.width * dpr * scale,
      composition.height * target.height / source.height * dpr * scale,
    );
    if (!pixels.isFinite || pixels.isEmpty) return;
    shared._prewarm(this, pixels);
  }

  /// Prewarms the initial strip via the off-UI software/LZ4 worker pipeline
  /// and resolves once the first GPU texture is ready (much lower RAM than
  /// [prepareRaster] on high-DPR displays).
  Future<void> prewarmCache({
    Size? destinationSize,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    double devicePixelRatio = 1,
  }) {
    final shared = rasterCache;
    if (shared == null || !shared.enabled || _disposed) {
      return Future<void>.value();
    }
    prewarm(
      destinationSize: destinationSize,
      fit: fit,
      alignment: alignment,
      devicePixelRatio: devicePixelRatio,
    );
    final entry = _rasterEntry;
    if (entry == null ||
        entry.retired ||
        entry.rendering != null ||
        entry.rasterError != null ||
        (!entry.queuedForRaster && entry.inFlightStripStart < 0)) {
      return Future<void>.value();
    }
    final completer = Completer<void>();
    late final VoidCallback onUpdate;
    void finish() {
      if (!_disposed) {
        removeListener(onUpdate);
      }
      _prewarmCancels?.remove(finish);
      if (!completer.isCompleted) completer.complete();
    }

    onUpdate = () {
      final current = _rasterEntry;
      if (_disposed ||
          !shared.enabled ||
          shared._disposed ||
          current == null ||
          current.retired ||
          current.rendering != null ||
          current.rasterError != null ||
          (!current.queuedForRaster && current.inFlightStripStart < 0)) {
        finish();
      }
    };

    (_prewarmCancels ??= <VoidCallback>[]).add(finish);
    addListener(onUpdate);
    return completer.future;
  }

  /// Releases this player's pictures, prepared images and shared cache lease.
  void clearCache() {
    _completePrewarmWaiters();
    rasterCache?._release(this);
    pictureCache?._release(this);
    _rasterRejectedKey = null;
    _rasterRejectedGeneration = -1;
    _rasterGeneration++;
    for (final image in _rasterFrames ?? <ui.Image>[]) {
      image.dispose();
    }
    _rasterFrames = null;
    _rasterSize = null;
    _layoutDestinationSize = null;
    _layoutPixels = null;
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
    _sceneState?.dispose();
    _sceneState = null;
  }

  @override
  void dispose() {
    if (_disposed) return;
    final scene = _sceneState;
    if (scene != null) {
      _sceneState = null;
      composition.recycleScene(scene);
    }
    clearCache();
    if (_ownsDefaultRaster) {
      _ownsDefaultRaster = false;
      DefaultRasterCacheScope.release();
    }
    _sceneState = null;
    _disposed = true;
    super.dispose();
  }
}

extension PlaybackSampling on FastLottiePlayer {
  // Move only the private vector scene. Pictures, warm-up requests and
  // shared cache leases stay with the old player until it is disposed.
  bool inheritVectorScene(FastLottiePlayer previous) {
    final scene = previous._sceneState;
    if (scene == null ||
        mode is! _VectorRenderMode ||
        previous.mode is! _VectorRenderMode ||
        _sceneState != null) {
      return false;
    }
    final reused = composition.sceneTemplate.reuseVectorFork(scene);
    if (reused == null) return false;
    previous._sceneState = null;
    _sceneState = reused;
    if (previous._layoutDestinationSize != null) {
      _layoutDestinationSize = previous._layoutDestinationSize;
      _layoutFit = previous._layoutFit;
      _layoutAlignment = previous._layoutAlignment;
      _layoutFitted = previous._layoutFitted;
      _layoutSource = previous._layoutSource;
      _layoutTargetLocal = previous._layoutTargetLocal;
    }
    return true;
  }

  // Widget repaint filtering and drawing must use the same sample.
  double sampleForRepaint(double progress, bool useFrameRate) =>
      _relativeSample(progress, useFrameRate);
}
