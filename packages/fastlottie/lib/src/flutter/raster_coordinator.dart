part of 'player.dart';

/// Coordinates double-buffered textures, raster workers, and repaint hints.
final class _RasterCoordinator implements RasterWorkerListener<_RasterEntry> {
  _RasterCoordinator(
    this.cache, {
    String? diskCacheDirectory,
    int? workerCount,
  }) {
    workerPool = RasterWorkerPool<_RasterEntry>(
      listener: this,
      browserAssets: flutterWorkerAssets,
      workerCount: workerCount,
      maximumCompressedMemoryBytes: cache.maximumCompressedMemoryBytes,
      maximumDiskBytes: cache.maximumDiskBytes,
      deduplicateImageUploads: cache.deduplicateImageUploads,
      diskCacheDirectory: diskCacheDirectory,
      onSurfaceReady: _onSurfaceReady,
      onSurfaceError: _onSurfaceError,
    );
  }

  final FastLottieRasterCache cache;
  late final RasterWorkerPool<_RasterEntry> workerPool;

  final _highPriorityQueue = LinkedHashSet<_RasterEntry>.identity();
  final _lowPriorityQueue = LinkedHashSet<_RasterEntry>.identity();
  final _evictedPending = LinkedHashSet<_RasterEntry>.identity();
  final _activeDiskKeyRefs = <String, int>{};
  final _activeDiskKeys = <String>{};
  final _activeWorkerShards = <int, int>{};
  final _inFlightShards = Map<_RasterEntry, int>.identity();
  final _awaitingImages = <_RasterEntry>{};
  // Non-owning 64-bit fingerprint `(fpHi, fpLo, image)` for each entry's last
  // accepted buffer. Reused only while `image` is still a front/back buffer;
  // independent clone handles keep normal disposal intact.
  final _duplicateFrames = <_RasterEntry, (int, int, ui.Image)>{};
  final _decodeStarts = fastlottieTelemetryEnabled
      ? <_RasterEntry, int>{}
      : null;
  final _telemetryClock = fastlottieTelemetryEnabled
      ? (Stopwatch()..start())
      : null;
  int skippedImageUploads = 0;

  void onEntryPinned(_RasterEntry entry) {
    final key = entry.entryKey;
    final next = (_activeDiskKeyRefs[key] ?? 0) + 1;
    _activeDiskKeyRefs[key] = next;
    if (next == 1) _activeDiskKeys.add(key);
  }

  void onEntryUnpinned(_RasterEntry entry) {
    final key = entry.entryKey;
    final current = _activeDiskKeyRefs[key];
    if (current == null) return;
    if (current <= 1) {
      _activeDiskKeyRefs.remove(key);
      _activeDiskKeys.remove(key);
    } else {
      _activeDiskKeyRefs[key] = current - 1;
    }
  }

  void _forgetDuplicate(_RasterEntry entry) {
    _duplicateFrames.remove(entry);
  }

  void _rememberDuplicate(
    _RasterEntry entry,
    int fpHi,
    int fpLo,
    ui.Image image,
  ) {
    if (!cache.deduplicateImageUploads || (fpHi == 0 && fpLo == 0)) {
      _duplicateFrames.remove(entry);
      return;
    }
    _duplicateFrames[entry] = (fpHi, fpLo, image);
  }

  int _activeJobs = 0;
  bool _disposed = false;
  bool _pumpScheduled = false;
  int _missEpoch = 0;
  bool _missEpochPending = false;

  int _currentMissGuardStamp() {
    try {
      final binding = SchedulerBinding.instance;
      if (binding.schedulerPhase != SchedulerPhase.idle) {
        return binding.currentFrameTimeStamp.inMicroseconds;
      }
    } catch (_) {}
    if (!_missEpochPending) {
      _missEpochPending = true;
      scheduleMicrotask(() {
        _missEpochPending = false;
        _missEpoch++;
      });
    }
    return -(_missEpoch + 1);
  }

  // Cap the total of worker jobs and images being decoded. Browser uploads
  // also have a limit relative to the number of live workers.
  int get _maximumInFlight {
    final limit = cache._inFlightLimit ?? cache.maximumInFlight;
    return kIsWeb
        ? math.min(limit, math.max(1, workerPool.browserWorkers * 2))
        : limit;
  }

  int _workerShard(_RasterEntry entry) =>
      entry.workerShard ??= workerPool.shardForKey(
        entry.entryKey,
        weight: math.max(
          1,
          entry.key.$2.width.toInt() *
              entry.key.$2.height.toInt() *
              entry.sourceFrames,
        ),
      );

  bool _canDispatch(_RasterEntry entry) {
    if (_activeJobs >= _maximumInFlight) return false;
    final shard = _workerShard(entry);
    // Keep first-image work cancelable during viewport churn; cold entries
    // spread across idle workers via shardForKey. Once an entry has an image,
    // allow 2-deep per native shard so lookahead stays fed.
    final shardLimit = kIsWeb || entry.rendering == null ? 1 : 2;
    if ((_activeWorkerShards[shard] ?? 0) >= shardLimit) return false;
    if (!kIsWeb) return true;
    // Multiple browser workers can fail asynchronously. Keep new inline
    // work on a single slot even when more than one shard fell back.
    return !workerPool.isInlineShard(shard) ||
        !_activeWorkerShards.keys.any(workerPool.isInlineShard);
  }

  int get activeJobCount => _activeJobs;
  int get pendingCount =>
      _activeJobs + _highPriorityQueue.length + _lowPriorityQueue.length;

  void clearPending({bool notifyInFlight = false}) {
    final cleared = Set<_RasterEntry>.identity();
    for (final entry in _highPriorityQueue) {
      entry.queuedForRaster = false;
      entry.queuedHighPriority = false;
      entry.pendingStripStart = -1;
      entry.pendingStripCount = 0;
      if (!entry.retired && entry.users.isNotEmpty) cleared.add(entry);
    }
    for (final entry in _lowPriorityQueue) {
      entry.queuedForRaster = false;
      entry.queuedHighPriority = false;
      entry.pendingStripStart = -1;
      entry.pendingStripCount = 0;
      if (!entry.retired && entry.users.isNotEmpty) cleared.add(entry);
    }
    _highPriorityQueue.clear();
    _lowPriorityQueue.clear();
    _evictedPending.clear();
    if (notifyInFlight) {
      for (final entry in _inFlightShards.keys) {
        if (!entry.retired &&
            entry.rendering == null &&
            entry.users.isNotEmpty) {
          cleared.add(entry);
        }
      }
      for (final entry in _awaitingImages) {
        if (!entry.retired &&
            entry.rendering == null &&
            entry.users.isNotEmpty) {
          cleared.add(entry);
        }
      }
    }
    if (cleared.isNotEmpty) {
      scheduleMicrotask(() {
        if (_disposed) return;
        for (final entry in cleared) {
          if (!entry.retired && entry.users.isNotEmpty) {
            _notifyUsers(entry);
          }
        }
      });
    }
  }

  void _releaseEntryShardWeight(_RasterEntry entry) {
    if (entry.workerShard != null) {
      workerPool.releaseEntryShard(entry.entryKey);
      entry.workerShard = null;
    }
  }

  void onEntryReleased(_RasterEntry entry) {
    _evictedPending.remove(entry);
    _forgetDuplicate(entry);
    if (entry.inFlightStripStart >= 0) {
      workerPool.cancelInFlight(entry);
    } else {
      _releaseEntryShardWeight(entry);
    }
    if (entry.queuedForRaster) {
      _highPriorityQueue.remove(entry);
      _lowPriorityQueue.remove(entry);
      entry.queuedForRaster = false;
    }
    entry.queuedHighPriority = false;
    entry.pendingStripStart = -1;
    entry.pendingStripCount = 0;
  }

  void onEntryDemoted(_RasterEntry entry) {
    _forgetDuplicate(entry);
    if (entry.inFlightStripStart >= 0) {
      workerPool.cancelInFlight(entry);
    }
    if (entry.pendingStripStart >= 0) {
      if (entry.desiredFrameIndex >= 0 &&
          (entry.queuedHighPriority || entry.rendering == null)) {
        final start = _stripStartFor(entry, entry.desiredFrameIndex);
        entry.pendingStripStart = start;
        entry.pendingStripCount = _stripCountFor(
          entry,
          start,
          entry.totalFrames,
        );
        if (entry.queuedForRaster && !entry.queuedHighPriority) {
          _lowPriorityQueue.remove(entry);
          entry.queuedHighPriority = true;
          _highPriorityQueue.add(entry);
        }
      } else {
        final start = _stripStartFor(entry, entry.pendingStripStart);
        entry.pendingStripStart = start;
        entry.pendingStripCount = _stripCountFor(
          entry,
          start,
          entry.totalFrames,
        );
      }
    }
    if (entry.rendering == null &&
        entry.inFlightStripStart < 0 &&
        !entry.queuedForRaster &&
        entry.desiredFrameIndex >= 0 &&
        cache._enabled &&
        !entry.retired &&
        entry.rasterError == null &&
        entry.users.isNotEmpty) {
      final start = _stripStartFor(entry, entry.desiredFrameIndex);
      final count = _stripCountFor(entry, start, entry.totalFrames);
      _requestStrip(entry, start, count, highPriority: true);
    }
  }

  static bool _stripContains(int stripStart, int stripCount, int frameIndex) =>
      stripCount > 0 &&
      frameIndex >= stripStart &&
      frameIndex < stripStart + stripCount;

  bool _needsFirstFrame(_RasterEntry entry) =>
      cache.progressiveFirstFrame &&
      entry.rendering == null &&
      entry.framesPerStrip > 1 &&
      entry.totalFrames > entry.framesPerStrip;

  // A bootstrap frame can overlap a requested strip without satisfying it.
  static bool _coversStrip(int start, int count, int wanted, int wantedCount) =>
      count > 0 && wanted >= start && wanted + wantedCount <= start + count;

  int _stripStartFor(_RasterEntry entry, int frameIndex) {
    if (_needsFirstFrame(entry)) return frameIndex;
    if (entry.framesPerStrip <= 1 || entry.poster || entry.totalFrames <= 1) {
      return frameIndex;
    }
    return (frameIndex ~/ entry.framesPerStrip) * entry.framesPerStrip;
  }

  int _stripCountFor(_RasterEntry entry, int stripStart, int total) {
    if (_needsFirstFrame(entry)) return 1;
    if (entry.framesPerStrip <= 1 || entry.poster || total <= 1) {
      return 1;
    }
    return math.min(entry.framesPerStrip, total - stripStart);
  }

  int _nextStripStart(
    _RasterEntry entry,
    int currentStart,
    int currentCount,
    int total,
  ) {
    if (entry.framesPerStrip <= 1 || entry.poster || total <= 1) {
      return (currentStart + 1) % total;
    }
    final next = (currentStart + currentCount) % total;
    // A bootstrap may start anywhere inside the regular strip grid.
    return _stripStartFor(entry, next);
  }

  void prewarm(FastLottiePlayer player, Size rawPixels) {
    if (!cache._enabled || player.isDisposed) return;
    final keySize = FastLottieRasterCache._rasterPixelSize(rawPixels);
    final c = player.composition;
    final poster = player.isPoster;
    final rateKey = poster || c.isStatic
        ? 0
        : cache._rateKey(c, player.maximumFrameRate);

    var entry = player._rasterEntry;
    if (entry == null ||
        entry.retired ||
        entry.key.$2 != keySize ||
        entry.key.$3 != poster ||
        entry.key.$4 != rateKey) {
      if (entry == null &&
          player._rasterRejectedKey == (keySize, rateKey) &&
          player._rasterRejectedGeneration == cache._admissionGeneration) {
        return;
      }
      cache._release(player);
      entry = cache._acquire(player, keySize);
      player._rasterEntry = entry;
      if (entry == null) {
        player._rasterRejectedKey = (keySize, rateKey);
        player._rasterRejectedGeneration = cache._admissionGeneration;
        return;
      } else {
        player._rasterRejectedKey = null;
      }
    }
    if (entry.rendering != null ||
        entry.surfaceHasFrame ||
        entry.surfaceCreating ||
        entry.retired ||
        entry.rasterError != null) {
      return;
    }
    workerPool.touchDiskEntry(entry.entryKey);
    if (entry.useHardwareSurface && !entry.surfaceFailed) {
      if (!entry.surfacePrewarmed &&
          !entry.surfaceInFlight &&
          entry.textureId == null) {
        entry.desiredFrameIndex = 0;
        _requestSurfaceCachePrewarm(entry, 0);
      }
      return;
    }
    if (entry.inFlightStripStart < 0) {
      final total = entry.totalFrames;
      final stripStart = _stripStartFor(entry, 0);
      final stripCount = _stripCountFor(entry, stripStart, total);
      _requestStrip(entry, stripStart, stripCount, highPriority: false);
    }
  }

  int? lookupOrStartHardwareSurface(
    FastLottiePlayer player,
    Size rawPixels,
    double relative,
  ) {
    final keySize = FastLottieRasterCache._rasterPixelSize(rawPixels);
    final c = player.composition;
    final poster = player.isPoster;
    final rateKey = poster || c.isStatic
        ? 0
        : cache._rateKey(c, player.maximumFrameRate);

    var entry = player._rasterEntry;
    if (entry == null ||
        entry.retired ||
        entry.key.$2 != keySize ||
        entry.key.$3 != poster ||
        entry.key.$4 != rateKey) {
      if (entry == null &&
          player._rasterRejectedKey == (keySize, rateKey) &&
          player._rasterRejectedGeneration == cache._admissionGeneration) {
        return null;
      }
      cache._release(player);
      entry = cache._acquire(player, keySize);
      player._rasterEntry = entry;
      if (entry == null) {
        player._rasterRejectedKey = (keySize, rateKey);
        player._rasterRejectedGeneration = cache._admissionGeneration;
        return null;
      } else {
        player._rasterRejectedKey = null;
      }
    }
    if (entry.rasterError != null ||
        !entry.useHardwareSurface ||
        entry.surfaceFailed) {
      return null;
    }

    final total = entry.totalFrames;
    final index = c.isStatic || entry.poster || total <= 1
        ? 0
        : (relative / entry.frameStep + 1e-7).floor().clamp(0, total - 1);
    entry.desiredFrameIndex = index;
    workerPool.touchDiskEntry(entry.entryKey);

    final tid = entry.textureId;
    if (entry.surfaceHasFrame && tid != null && entry.surfaceHandle != 0) {
      cache._hits++;
      if (index != entry.lastRequestedSurfaceFrame) {
        _requestSurfaceFrame(entry, index);
      }
      return tid;
    }
    if (tid != null && entry.surfaceHandle != 0) {
      if (!entry.surfaceInFlight && index != entry.lastRequestedSurfaceFrame) {
        _requestSurfaceFrame(entry, index);
      }
      return null;
    }
    if (!entry.surfaceCreating) {
      _ensureEntrySurface(entry);
    }
    return null;
  }

  bool advanceHardwareSurface(_RasterEntry entry, double relative) {
    if (_disposed ||
        !cache._enabled ||
        entry.retired ||
        entry.rasterError != null ||
        !entry.surfaceHasFrame ||
        entry.surfaceHandle == 0) {
      return false;
    }
    final total = entry.totalFrames;
    final index = entry.poster || total <= 1
        ? 0
        : (relative / entry.frameStep + 1e-7).floor().clamp(0, total - 1);
    cache._hits++;
    if (index != entry.lastRequestedSurfaceFrame) {
      _requestSurfaceFrame(entry, index);
    }
    return true;
  }

  void _ensureEntrySurface(_RasterEntry entry) {
    if (!entry.useHardwareSurface ||
        entry.surfaceCreating ||
        entry.surfaceFailed ||
        entry.textureId != null ||
        entry.retired ||
        _disposed) {
      return;
    }
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final res = _HardwareSurfaceBridge.createSurface(pw, ph);
    if (res == null) {
      entry.surfaceFailed = true;
      return;
    }
    entry.surfaceCreating = true;
    entry.textureId = res.textureId;
    entry.surfaceHandle = res.surfaceHandle;
    final ringBytes = FastLottieRasterCache._hardwareSurfaceBytes(pw, ph);
    entry.surfaceBytes = ringBytes;
    cache._surfaceGpuBytes += ringBytes;
    cache._hardwareSurfaceEntries++;
    final initialFrame = entry.desiredFrameIndex >= 0
        ? entry.desiredFrameIndex
        : 0;
    _requestSurfaceFrame(entry, initialFrame);
  }

  void _requestSurfaceCachePrewarm(_RasterEntry entry, int frameIndex) {
    if (_disposed ||
        !cache._enabled ||
        entry.retired ||
        entry.rasterError != null ||
        entry.users.isEmpty ||
        entry.surfaceInFlight ||
        entry.surfacePrewarmed) {
      return;
    }
    entry.surfaceInFlight = true;
    entry.surfaceInFlightIsPrewarm = true;
    final c = entry.users.first.composition;
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final effectiveStep = entry.poster || c.isStatic || entry.sourceFrames <= 1
        ? 0.0
        : entry.frameStep;
    final shard = _workerShard(entry);
    try {
      workerPool.dispatchSurfaceFrame(
        context: entry,
        shard: shard,
        dispatchedGen: entry.stripGeneration,
        scene: c.sceneTemplate,
        sourceBytes: c.workerSource,
        contentKey: c.contentKey,
        entryKey: entry.entryKey,
        frameIndex: frameIndex,
        startFrame: c.startFrame,
        frameStep: effectiveStep,
        width: pw,
        height: ph,
        totalFrames: entry.sourceFrames,
        poster: entry.poster,
        surfaceHandle: 0,
        cacheOnlyPrewarm: true,
      );
    } catch (error) {
      _onSurfaceError(entry, error, interrupted: false);
    }
  }

  void _requestSurfaceFrame(_RasterEntry entry, int frameIndex) {
    if (_disposed ||
        !cache._enabled ||
        entry.retired ||
        entry.rasterError != null ||
        entry.users.isEmpty ||
        entry.surfaceHandle == 0) {
      return;
    }
    entry.lastRequestedSurfaceFrame = frameIndex;
    entry.desiredFrameIndex = frameIndex;
    if (entry.surfaceInFlight) {
      entry.pendingSurfaceFrame = frameIndex;
      return;
    }
    entry.surfaceInFlight = true;
    entry.surfaceInFlightIsPrewarm = false;
    entry.pendingSurfaceFrame = -1;
    final c = entry.users.first.composition;
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final effectiveStep = entry.poster || c.isStatic || entry.sourceFrames <= 1
        ? 0.0
        : entry.frameStep;
    final shard = _workerShard(entry);
    try {
      workerPool.dispatchSurfaceFrame(
        context: entry,
        shard: shard,
        dispatchedGen: entry.stripGeneration,
        scene: c.sceneTemplate,
        sourceBytes: c.workerSource,
        contentKey: c.contentKey,
        entryKey: entry.entryKey,
        frameIndex: frameIndex,
        startFrame: c.startFrame,
        frameStep: effectiveStep,
        width: pw,
        height: ph,
        totalFrames: entry.sourceFrames,
        poster: entry.poster,
        surfaceHandle: entry.surfaceHandle,
      );
    } catch (error) {
      _onSurfaceError(entry, error, interrupted: false);
    }
  }

  void _onSurfaceError(
    _RasterEntry entry,
    Object error, {
    required bool interrupted,
  }) {
    final wasPrewarm = entry.surfaceInFlightIsPrewarm;
    entry.surfaceInFlight = false;
    entry.surfaceInFlightIsPrewarm = false;
    entry.pendingSurfaceFrame = -1;
    if (_disposed || entry.retired) return;
    if (wasPrewarm) return;
    if (interrupted &&
        !entry.retriedWorkerFailure &&
        entry.surfaceHandle != 0 &&
        entry.desiredFrameIndex >= 0 &&
        cache._enabled &&
        entry.users.isNotEmpty) {
      entry.retriedWorkerFailure = true;
      _requestSurfaceFrame(entry, entry.desiredFrameIndex);
      return;
    }
    cache._lastError = error;
    disposeEntrySurface(entry, immediate: true);
    entry.surfaceFailed = true;
    if (entry.users.isNotEmpty) {
      scheduleMicrotask(() {
        if (!_disposed && !entry.retired && entry.users.isNotEmpty) {
          _notifyUsers(entry);
        }
      });
    }
  }

  void _onSurfaceReady(
    _RasterEntry entry,
    int dispatchedGen, {
    required int frameIndex,
    required bool presented,
    required int vectorCount,
    required int compressedCount,
    required int renderMicros,
  }) {
    final wasPrewarm = entry.surfaceInFlightIsPrewarm;
    entry.surfaceInFlight = false;
    entry.surfaceInFlightIsPrewarm = false;
    if (fastlottieTelemetryEnabled) {
      cache._workerRenderMicros += renderMicros;
    }
    if (vectorCount > 0) cache._vectorRasterizedFrames += vectorCount;
    if (compressedCount > 0) cache._compressedCacheHits += compressedCount;
    if (presented) cache._surfacePresents++;

    if (_disposed || entry.retired || entry.users.isEmpty) {
      entry.pendingSurfaceFrame = -1;
      return;
    }
    if (wasPrewarm) {
      entry.surfacePrewarmed = true;
    } else if (!entry.surfaceHasFrame) {
      entry.surfaceCreating = false;
      if (presented) {
        entry.surfaceHasFrame = true;
        _notifyUsers(entry);
      } else {
        disposeEntrySurface(entry, immediate: true);
        entry.surfaceFailed = true;
        _notifyUsers(entry);
        return;
      }
    }
    final pending = entry.pendingSurfaceFrame;
    if (pending >= 0 && cache._enabled && entry.surfaceHandle != 0) {
      entry.pendingSurfaceFrame = -1;
      _requestSurfaceFrame(entry, pending);
    }
  }

  void disposeEntrySurface(_RasterEntry entry, {bool immediate = false}) {
    final tid = entry.textureId;
    final handle = entry.surfaceHandle;
    entry.textureId = null;
    entry.surfaceHandle = 0;
    entry.surfaceCreating = false;
    entry.surfaceHasFrame = false;
    entry.surfaceInFlight = false;
    entry.surfaceInFlightIsPrewarm = false;
    entry.pendingSurfaceFrame = -1;
    entry.lastRequestedSurfaceFrame = -1;
    if (entry.surfaceBytes > 0) {
      cache._surfaceGpuBytes -= entry.surfaceBytes;
      entry.surfaceBytes = 0;
    }
    if (tid != null) {
      cache._hardwareSurfaceEntries--;
    }
    if (tid != null || handle != 0) {
      _HardwareSurfaceBridge.disposeSurface(
        tid ?? -1,
        handle,
        immediate: immediate || _disposed,
      );
    }
  }

  (_StripBuffer?, _RasterEntry?, int) lookup(
    FastLottiePlayer player,
    Size rawPixels,
    double relative, {
    required bool requestRaster,
  }) {
    final keySize = FastLottieRasterCache._rasterPixelSize(rawPixels);
    final c = player.composition;
    final poster = player.isPoster;
    final rateKey = poster || c.isStatic
        ? 0
        : cache._rateKey(c, player.maximumFrameRate);

    var entry = player._rasterEntry;
    if (entry == null ||
        entry.retired ||
        entry.key.$2 != keySize ||
        entry.key.$3 != poster ||
        entry.key.$4 != rateKey) {
      if (!requestRaster) return (null, null, 0);
      if (entry == null &&
          player._rasterRejectedKey == (keySize, rateKey) &&
          player._rasterRejectedGeneration == cache._admissionGeneration) {
        cache._misses++;
        return (null, null, 0);
      }
      cache._release(player);
      entry = cache._acquire(player, keySize, allowHardwareSurface: false);
      player._rasterEntry = entry;
      if (entry == null) {
        player._rasterRejectedKey = (keySize, rateKey);
        player._rasterRejectedGeneration = cache._admissionGeneration;
      } else {
        player._rasterRejectedKey = null;
      }
    }
    if (entry == null) {
      cache._misses++;
      return (null, null, 0);
    }
    if (entry.rasterError != null) {
      cache._misses++;
      return (null, null, 0);
    }
    if (entry.useHardwareSurface &&
        entry.textureId == null &&
        !entry.surfaceHasFrame &&
        !entry.surfaceCreating) {
      cache._convertUnusedSurfaceToStrip(entry);
    }

    final total = entry.totalFrames;
    final index = c.isStatic || entry.poster || total <= 1
        ? 0
        : (relative / entry.frameStep + 1e-7).floor().clamp(0, total - 1);

    workerPool.touchDiskEntry(entry.entryKey);

    // 1. Exact front-buffer hit.
    final front = entry.rendering;
    if (front != null && _stripContains(front.start, front.count, index)) {
      if (entry.desiredFrameIndex >= 0 && index != entry.desiredFrameIndex) {
        entry.hasPlayedAdvance = true;
      }
      entry.desiredFrameIndex = index;
      final slot = index - front.start;
      entry.lastRenderingSlot = slot;
      cache._hits++;
      if (requestRaster &&
          !entry.poster &&
          total > front.count &&
          entry.hasPlayedAdvance) {
        final nextStart = _nextStripStart(
          entry,
          front.start,
          front.count,
          total,
        );
        _ensurePrefetch(entry, nextStart);
      }
      return (front, entry, slot);
    }

    // 2. O(1) Back-buffer pointer swap when lookahead strip matches.
    final back = entry.background;
    if (back != null && _stripContains(back.start, back.count, index)) {
      final displaced = entry.rendering;
      entry.rendering = back;
      entry.background = null;
      entry.desiredFrameIndex = index;
      final slot = index - back.start;
      entry.lastRenderingSlot = slot;
      entry.hasPlayedAdvance = true;
      cache._bufferSwaps++;
      cache._hits++;

      cache._parkOrDisposeStrip(entry, displaced);
      if (requestRaster && !entry.poster && total > back.count) {
        final nextStart = _nextStripStart(entry, back.start, back.count, total);
        _ensurePrefetch(entry, nextStart);
      }
      return (back, entry, slot);
    }

    // 2.5. O(1) Resident GPU loop strip hit (zero worker decode, zero upload).
    if (entry.residentStrips.isNotEmpty) {
      final alignedStart =
          entry.framesPerStrip <= 1 || entry.poster || total <= 1
          ? index
          : (index ~/ entry.framesPerStrip) * entry.framesPerStrip;
      final parked = entry.residentStrips[alignedStart];
      if (parked != null && _stripContains(parked.start, parked.count, index)) {
        final promoted = cache._takeParkedStrip(entry, alignedStart)!;
        final displaced = entry.rendering;
        entry.rendering = promoted;
        entry.desiredFrameIndex = index;
        final slot = index - promoted.start;
        entry.lastRenderingSlot = slot;
        entry.hasPlayedAdvance = true;
        cache._bufferSwaps++;
        cache._hits++;
        cache._residentStripHits++;

        cache._parkOrDisposeStrip(entry, displaced);
        if (requestRaster && !entry.poster && total > promoted.count) {
          final nextStart = _nextStripStart(
            entry,
            promoted.start,
            promoted.count,
            total,
          );
          _ensurePrefetch(entry, nextStart);
        }
        return (promoted, entry, slot);
      }
    }

    // 3. Miss on exact index (seek, startup, or worker still in flight).
    cache._misses++;
    if (front != null && !_stripContains(front.start, front.count, index)) {
      entry.hasPlayedAdvance = true;
    }

    // Multi-user intra-frame thrash guard: if multiple caller-driven players
    // share one entry at conflicting phases within the same display frame, do
    // not let the second player cancel the first player's in-flight strip or
    // discard lookahead.
    if (requestRaster && entry.users.length > 1) {
      final frameStamp = _currentMissGuardStamp();
      if (entry.lastMissFrameStamp == frameStamp &&
          !identical(entry.lastMissPlayer, player) &&
          (entry.inFlightStripStart >= 0 || entry.queuedForRaster)) {
        if (front != null && front.count > 0) {
          final fallbackSlot = entry.lastRenderingSlot.clamp(
            0,
            front.count - 1,
          );
          return (front, entry, fallbackSlot);
        }
        return (null, null, 0);
      }
      entry.lastMissFrameStamp = frameStamp;
      entry.lastMissPlayer = player;
    }

    if (requestRaster &&
        back != null &&
        !_stripContains(back.start, back.count, index)) {
      entry.background = null;
      cache._parkOrDisposeStrip(entry, back);
    }

    entry.desiredFrameIndex = index;
    if (requestRaster && cache._enabled) {
      final stripStart = _stripStartFor(entry, index);
      final stripCount = _stripCountFor(entry, stripStart, total);
      _requestStrip(entry, stripStart, stripCount, highPriority: true);
    }

    // If a valid front buffer already exists, hold the last rendered slot
    // to avoid stalling the UI thread with costly vector rasterization.
    if (front != null && front.count > 0) {
      final fallbackSlot = entry.lastRenderingSlot.clamp(0, front.count - 1);
      return (front, entry, fallbackSlot);
    }

    return (null, null, 0);
  }

  void _ensurePrefetch(_RasterEntry entry, int nextStart) {
    if (!cache._enabled ||
        entry.retired ||
        entry.rasterError != null ||
        entry.users.isEmpty) {
      return;
    }
    final resident = entry.residentStrips[nextStart];
    if (resident != null &&
        _stripContains(resident.start, resident.count, nextStart)) {
      return;
    }
    final back = entry.background;
    if (back != null && _stripContains(back.start, back.count, nextStart)) {
      return;
    }
    if (entry.inFlightStripStart == nextStart &&
        entry.inFlightStripCount >=
            _stripCountFor(entry, nextStart, entry.totalFrames)) {
      return;
    }
    final nextCount = _stripCountFor(entry, nextStart, entry.totalFrames);
    _requestStrip(entry, nextStart, nextCount, highPriority: false);
  }

  void _requestStrip(
    _RasterEntry entry,
    int stripStart,
    int stripCount, {
    required bool highPriority,
  }) {
    _evictedPending.remove(entry);
    if (entry.inFlightStripStart == stripStart &&
        entry.inFlightStripCount >= stripCount) {
      entry.pendingStripStart = -1;
      entry.pendingStripCount = 0;
      entry.queuedHighPriority = false;
      return;
    }
    if (entry.inFlightStripStart >= 0) {
      // Latest desire wins without growing a request backlog.
      // Once a front buffer exists, cancel an in-flight multi-frame strip if
      // an urgent miss supersedes it (e.g. seek or fast scroll); on cold start
      // let the initial strip finish rather than starving first-frame delivery.
      if (highPriority &&
          entry.rendering != null &&
          entry.inFlightStripCount > 1 &&
          !_stripContains(
            entry.inFlightStripStart,
            entry.inFlightStripCount,
            stripStart,
          )) {
        workerPool.cancelInFlight(entry);
      }
      entry.pendingStripStart = stripStart;
      entry.pendingStripCount = stripCount;
      entry.queuedHighPriority = highPriority;
      return;
    }
    final canDispatch = _canDispatch(entry);
    if (!canDispatch ||
        entry.queuedForRaster ||
        _highPriorityQueue.isNotEmpty ||
        (!highPriority && _lowPriorityQueue.isNotEmpty)) {
      if (!entry.queuedForRaster) {
        final totalQueued =
            _highPriorityQueue.length + _lowPriorityQueue.length;
        if (totalQueued >= cache.maximumPendingFrames) {
          // A speculative strip must not displace a frame needed now.
          if (!highPriority && _lowPriorityQueue.isEmpty) return;
          final victimQueue = _lowPriorityQueue.isNotEmpty
              ? _lowPriorityQueue
              : _highPriorityQueue;
          final victim = victimQueue.first;
          onEntryReleased(victim);
          if (!victim.retired && victim.users.isNotEmpty) {
            if (victim.users.length == 1) {
              victim.users.first._completePrewarmWaiters();
            } else {
              for (final user in victim.users.toList(growable: false)) {
                user._completePrewarmWaiters();
              }
            }
            if (victim.rendering == null &&
                victim.rasterError == null &&
                victim.desiredFrameIndex >= 0) {
              _evictedPending.add(victim);
            }
          }
        }
        entry.queuedForRaster = true;
        entry.queuedHighPriority = highPriority;
        (highPriority ? _highPriorityQueue : _lowPriorityQueue).add(entry);
      } else if (highPriority && !entry.queuedHighPriority) {
        // Promote a previously queued lookahead entry to the high-priority lane.
        _lowPriorityQueue.remove(entry);
        entry.queuedHighPriority = true;
        _highPriorityQueue.add(entry);
      } else if (!highPriority && entry.queuedHighPriority) {
        // A seek back to the front buffer can replace an urgent miss with
        // lookahead. The replacement should not inherit the old priority.
        _highPriorityQueue.remove(entry);
        entry.queuedHighPriority = false;
        _lowPriorityQueue.add(entry);
      }
      entry.pendingStripStart = stripStart;
      entry.pendingStripCount = stripCount;
      if (canDispatch) _pumpPending();
      return;
    }
    _dispatchEntryStrip(entry, stripStart, stripCount);
  }

  int _shardForStrip(_RasterEntry entry, int stripStart) {
    final baseShard = _workerShard(entry);
    final workers = workerPool.workerCount;
    // Fan out strips of a single/dual large hero animation across idle worker
    // shards when disk caching is inactive so high-resolution frames (~512px+)
    // utilize both parallel CPU rendering and the combined compressed RAM pool
    // across all workers. Small stickers stay on one shard to avoid duplicating
    // scenes/workspaces across isolates.
    final frameBytes =
        entry.key.$2.width.toInt() * entry.key.$2.height.toInt() * 4;
    if (!kIsWeb &&
        workers > 1 &&
        workerPool.diskCacheDirectory == null &&
        cache._entries.length <= 2 &&
        frameBytes >= 512 * 1024 &&
        entry.totalFrames > entry.framesPerStrip) {
      final fanout = math.min(2, workers);
      final stripOrdinal = stripStart ~/ math.max(1, entry.framesPerStrip);
      return (baseShard + (stripOrdinal % fanout)) % workers;
    }
    return baseShard;
  }

  void _dispatchEntryStrip(_RasterEntry entry, int stripStart, int stripCount) {
    if (_disposed ||
        !cache._enabled ||
        entry.retired ||
        entry.rasterError != null ||
        entry.users.isEmpty) {
      return;
    }
    // Unpinned texture entries do not keep a compiled composition alive.
    final c = entry.users.first.composition;
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final effectiveStep = entry.poster || c.isStatic || entry.sourceFrames <= 1
        ? 0.0
        : entry.frameStep;

    entry.inFlightStripStart = stripStart;
    entry.inFlightStripCount = stripCount;
    final dispatchedGen = entry.stripGeneration;
    final shard = _shardForStrip(entry, stripStart);
    _inFlightShards[entry] = shard;
    _activeWorkerShards[shard] = (_activeWorkerShards[shard] ?? 0) + 1;
    _activeJobs++;

    try {
      workerPool.dispatchStrip(
        context: entry,
        shard: shard,
        dispatchedGen: dispatchedGen,
        scene: c.sceneTemplate,
        sourceBytes: c.workerSource,
        contentKey: c.contentKey,
        entryKey: entry.entryKey,
        stripStart: stripStart,
        stripCount: stripCount,
        startFrame: c.startFrame,
        frameStep: effectiveStep,
        width: pw,
        height: ph,
        totalFrames: entry.sourceFrames,
        poster: entry.poster,
      );
    } catch (error) {
      onStripError(entry, error);
    }
  }

  @override
  void onStripReady(
    _RasterEntry entry,
    int dispatchedGen, {
    required String entryKey,
    required int stripStart,
    required int stripCount,
    required int stripWidth,
    required int stripHeight,
    required Uint8List bgraBytes,
    required bool vectorRendered,
    required int vectorCount,
    required bool compressedHit,
    required int compressedCount,
    required int entryDiskBytes,
    required int renderMicros,
    required int kernelCalls,
    required int geometryCopyBytes,
    required int transferBytes,
    required int fpHi,
    required int fpLo,
    required int cropX,
    required int cropY,
    required int cropW,
    required int cropH,
    required int uniqueCount,
    required Uint8List? slotMap,
  }) {
    entry.retriedWorkerFailure = false;
    if (fastlottieTelemetryEnabled) {
      cache
        .._workerRenderMicros += renderMicros
        .._nativeKernelCalls += kernelCalls;
    }
    cache._isolateTransferBytes += transferBytes;
    if (_disposed || entry.retired || entry.users.isEmpty) {
      _finishJob(entry, scheduleFollowup: false);
      return;
    }
    if (vectorRendered) {
      cache._vectorRasterizedFrames += vectorCount;
    }
    if (compressedHit) {
      cache._compressedCacheHits += compressedCount;
    }
    if (entryDiskBytes > 0 && workerPool.needsDiskBudgetEnforcement) {
      workerPool.enforceDiskBudget(_activeDiskKeys);
    }

    // If the entry was demoted to a smaller strip size while in flight,
    // skip GPU upload of the oversized texture (worker cache already recorded
    // the rendered frames) and schedule the new strip.
    if (dispatchedGen != entry.stripGeneration) {
      if (entry.pendingStripStart < 0 && entry.desiredFrameIndex >= 0) {
        final desired = entry.desiredFrameIndex;
        final front = entry.rendering;
        if (front == null ||
            !_stripContains(front.start, front.count, desired)) {
          final start = _stripStartFor(entry, desired);
          entry.pendingStripStart = start;
          entry.pendingStripCount = _stripCountFor(
            entry,
            start,
            entry.totalFrames,
          );
          entry.queuedHighPriority = true;
        }
      }
      _finishJob(entry, scheduleFollowup: true);
      return;
    }

    // Skip expensive GPU upload if a front buffer already exists and
    // caller moved past this strip (unless it matches next lookahead).
    final total = entry.totalFrames;
    final front = entry.rendering;
    final expectedLookahead =
        front != null && !entry.poster && total > front.count
        ? _nextStripStart(entry, front.start, front.count, total)
        : -1;
    final wantedNow = _stripContains(
      stripStart,
      stripCount,
      entry.desiredFrameIndex,
    );
    final queuedOverride =
        entry.pendingStripStart >= 0 &&
        entry.pendingStripStart != stripStart &&
        (entry.queuedHighPriority || stripStart != expectedLookahead);
    if (front != null && queuedOverride && !wantedNow) {
      _finishJob(entry, scheduleFollowup: true);
      return;
    }

    // Zero-texture fast path for all-transparent strips.
    if (cropW <= 0 ||
        cropH <= 0 ||
        uniqueCount <= 0 ||
        stripWidth <= 0 ||
        stripHeight <= 0) {
      _onImageDecoded(
        entry,
        stripStart,
        stripCount,
        dispatchedGen,
        null,
        cropX: 0,
        cropY: 0,
        cropW: 0,
        cropH: 0,
        uniqueCount: 0,
        slotMap: null,
        fpHi: 0,
        fpLo: 0,
        fromDecodeQueue: false,
      );
      return;
    }

    try {
      final hasFingerprint =
          cache.deduplicateImageUploads && (fpHi != 0 || fpLo != 0);
      final previous = hasFingerprint ? _duplicateFrames[entry] : null;
      if (previous != null &&
          (identical(previous.$3, entry.rendering?.image) ||
              identical(previous.$3, entry.background?.image)) &&
          previous.$3.width == stripWidth &&
          previous.$3.height == stripHeight &&
          previous.$1 == fpHi &&
          previous.$2 == fpLo) {
        final image = previous.$3.clone();
        if (fastlottieTelemetryEnabled) skippedImageUploads++;
        _onImageDecoded(
          entry,
          stripStart,
          stripCount,
          dispatchedGen,
          image,
          cropX: cropX,
          cropY: cropY,
          cropW: cropW,
          cropH: cropH,
          uniqueCount: uniqueCount,
          slotMap: slotMap,
          fpHi: fpHi,
          fpLo: fpLo,
          fromDecodeQueue: false,
        );
        return;
      }
      final shard = _inFlightShards.remove(entry) ?? _workerShard(entry);
      if (!kIsWeb || !workerPool.isInlineShard(shard)) {
        _releaseWorker(shard);
        _awaitingImages.add(entry);
        _pumpPending();
      }
      if (fastlottieTelemetryEnabled) {
        _decodeStarts![entry] = _telemetryClock!.elapsedMicroseconds;
      }
      FlutterPixelBridge.decodeBgra(
        bgraBytes,
        stripWidth,
        stripHeight,
        (image) => _onImageDecoded(
          entry,
          stripStart,
          stripCount,
          dispatchedGen,
          image,
          cropX: cropX,
          cropY: cropY,
          cropW: cropW,
          cropH: cropH,
          uniqueCount: uniqueCount,
          slotMap: slotMap,
          fpHi: hasFingerprint ? fpHi : 0,
          fpLo: hasFingerprint ? fpLo : 0,
        ),
      );
    } catch (error) {
      onStripError(entry, error);
    }
  }

  @override
  void onWorkerInterrupted(_RasterEntry entry, Object error) {
    entry.surfaceInFlight = false;
    entry.surfaceInFlightIsPrewarm = false;
    if (entry.retriedWorkerFailure) {
      onStripError(entry, error);
      return;
    }
    entry.retriedWorkerFailure = true;
    if (entry.pendingStripStart < 0) {
      final desired = entry.desiredFrameIndex;
      final front = entry.rendering;
      final fallbackIdx = entry.inFlightStripStart >= 0
          ? entry.inFlightStripStart
          : desired;
      final start =
          desired >= 0 &&
              (front == null ||
                  !_stripContains(front.start, front.count, desired))
          ? _stripStartFor(entry, desired)
          : (fallbackIdx >= 0 ? _stripStartFor(entry, fallbackIdx) : -1);
      if (start >= 0) {
        entry.pendingStripStart = start;
        entry.pendingStripCount = _stripCountFor(
          entry,
          start,
          entry.totalFrames,
        );
      }
    }
    _finishJob(entry, scheduleFollowup: true);
  }

  @override
  void onStripError(_RasterEntry entry, Object error) {
    cache._lastError = error;
    final active = !_disposed && !entry.retired;
    if (active) {
      entry.rasterError = error;
      disposeEntrySurface(entry);
      cache._releaseFailedEntryResources(entry);
    }
    _finishJob(entry, scheduleFollowup: false);
    if (!active) return;
    if (entry.users.isEmpty) {
      cache._evict(entry);
      return;
    }
    scheduleMicrotask(() {
      if (!_disposed && !entry.retired) _notifyUsers(entry);
    });
  }

  @override
  void onStripCancelled(_RasterEntry entry, int dispatchedGen) {
    final active = !_disposed && !entry.retired && entry.users.isNotEmpty;
    _finishJob(entry, scheduleFollowup: active);
  }

  void _onImageDecoded(
    _RasterEntry entry,
    int stripStart,
    int stripCount,
    int dispatchedGen,
    ui.Image? image, {
    required int cropX,
    required int cropY,
    required int cropW,
    required int cropH,
    required int uniqueCount,
    required Uint8List? slotMap,
    int fpHi = 0,
    int fpLo = 0,
    bool fromDecodeQueue = true,
  }) {
    final imgBytes = image == null ? 0 : image.width * image.height * 4;
    if (fromDecodeQueue && !_disposed && image != null) {
      cache._recordFrameUpload(imgBytes);
    }
    if (fastlottieTelemetryEnabled) {
      final decodeStartedMicros = _decodeStarts!.remove(entry);
      if (decodeStartedMicros != null) {
        cache._recordDecodeMicros(
          _telemetryClock!.elapsedMicroseconds - decodeStartedMicros,
        );
      }
    }
    if (_disposed ||
        entry.retired ||
        entry.users.isEmpty ||
        dispatchedGen != entry.stripGeneration) {
      image?.dispose();
      final active = !_disposed && !entry.retired && entry.users.isNotEmpty;
      final front = entry.rendering;
      if (active &&
          dispatchedGen != entry.stripGeneration &&
          entry.pendingStripStart < 0 &&
          entry.desiredFrameIndex >= 0 &&
          (front == null ||
              !_stripContains(
                front.start,
                front.count,
                entry.desiredFrameIndex,
              ))) {
        final start = _stripStartFor(entry, entry.desiredFrameIndex);
        entry.pendingStripStart = start;
        entry.pendingStripCount = _stripCountFor(
          entry,
          start,
          entry.totalFrames,
        );
        entry.queuedHighPriority = true;
      }
      _finishJob(entry, scheduleFollowup: active);
      return;
    }

    final total = entry.totalFrames;
    final front = entry.rendering;
    final wantedNow = _stripContains(
      stripStart,
      stripCount,
      entry.desiredFrameIndex,
    );
    final isEmptyFront = front == null;
    final expectedNext = front != null && !entry.poster && total > front.count
        ? _nextStripStart(entry, front.start, front.count, total)
        : -1;
    final isLookahead =
        !entry.poster &&
        total > 1 &&
        front != null &&
        stripStart == expectedNext &&
        !wantedNow;

    final nextStrip = _StripBuffer(
      image: image,
      start: stripStart,
      count: stripCount,
      cropX: cropX,
      cropY: cropY,
      cropW: cropW,
      cropH: cropH,
      uniqueCount: uniqueCount,
      slotMap: slotMap,
      owner: entry,
    );

    if (isEmptyFront || wantedNow) {
      final displaced = entry.rendering;
      entry.rendering = nextStrip;
      if (wantedNow) {
        entry.lastRenderingSlot = (entry.desiredFrameIndex - stripStart).clamp(
          0,
          stripCount - 1,
        );
      } else {
        entry.lastRenderingSlot = 0;
      }
      cache._bytes += imgBytes;
      cache._renderedFrames += stripCount;
      if (displaced != null) {
        cache._bufferSwaps++;
        cache._parkOrDisposeStrip(entry, displaced);
      }
      _notifyUsers(entry);

      if (!entry.poster &&
          total > stripCount &&
          entry.hasPlayedAdvance &&
          entry.pendingStripStart < 0) {
        final nextStart = _nextStripStart(entry, stripStart, stripCount, total);
        final back = entry.background;
        if (!entry.residentStrips.containsKey(nextStart) &&
            (back == null ||
                !_stripContains(back.start, back.count, nextStart))) {
          entry.pendingStripStart = nextStart;
          entry.pendingStripCount = _stripCountFor(entry, nextStart, total);
        }
      }
    } else if (isLookahead) {
      final oldBack = entry.background;
      entry.background = nextStrip;
      cache._bytes += imgBytes;
      cache._renderedFrames += stripCount;
      cache._parkOrDisposeStrip(entry, oldBack);
    } else if (!_stripContains(
          front.start,
          front.count,
          entry.desiredFrameIndex,
        ) &&
        (entry.pendingStripStart < 0 ||
            entry.pendingStripStart == stripStart)) {
      final displaced = entry.rendering;
      entry.rendering = nextStrip;
      entry.lastRenderingSlot = 0;
      cache._bytes += imgBytes;
      cache._renderedFrames += stripCount;
      if (displaced != null) {
        cache._bufferSwaps++;
        cache._parkOrDisposeStrip(entry, displaced);
      }
      _notifyUsers(entry);
    } else {
      image?.dispose();
    }

    if (image != null &&
        (fpHi != 0 || fpLo != 0) &&
        !_disposed &&
        !entry.retired &&
        entry.users.isNotEmpty &&
        (identical(image, entry.rendering?.image) ||
            identical(image, entry.background?.image))) {
      _rememberDuplicate(entry, fpHi, fpLo, image);
    } else {
      final current = _duplicateFrames[entry];
      if (current != null &&
          !identical(current.$3, entry.rendering?.image) &&
          !identical(current.$3, entry.background?.image)) {
        _forgetDuplicate(entry);
      }
    }
    _finishJob(entry, scheduleFollowup: true);
  }

  void _finishJob(_RasterEntry entry, {required bool scheduleFollowup}) {
    if (fastlottieTelemetryEnabled) _decodeStarts!.remove(entry);
    final activeShard = _inFlightShards.remove(entry);
    final wasAwaiting = _awaitingImages.remove(entry);
    if (!_disposed && !wasAwaiting && activeShard != null) {
      _releaseWorker(activeShard);
    }
    if ((activeShard != null || wasAwaiting) && _activeJobs > 0) {
      _activeJobs--;
    }
    entry.inFlightStripStart = -1;
    entry.inFlightStripCount = 0;
    if (entry.users.isEmpty) {
      _releaseEntryShardWeight(entry);
    }
    final nextPending = entry.pendingStripStart;
    final nextPendingCount = entry.pendingStripCount;
    final wasHigh = entry.queuedHighPriority;
    entry.pendingStripStart = -1;
    entry.pendingStripCount = 0;
    entry.queuedHighPriority = false;

    final front = entry.rendering;
    final back = entry.background;
    if (scheduleFollowup &&
        !_disposed &&
        cache._enabled &&
        !entry.retired &&
        entry.rasterError == null &&
        entry.users.isNotEmpty &&
        nextPending >= 0 &&
        !(front != null &&
            _coversStrip(
              front.start,
              front.count,
              nextPending,
              nextPendingCount,
            )) &&
        !entry.residentStrips.containsKey(nextPending) &&
        !(back != null &&
            _stripContains(back.start, back.count, nextPending))) {
      final resolvedCount = nextPendingCount > 0
          ? nextPendingCount
          : _stripCountFor(entry, nextPending, entry.totalFrames);
      _requestStrip(
        entry,
        nextPending,
        resolvedCount,
        highPriority:
            wasHigh ||
            front == null ||
            _stripContains(nextPending, resolvedCount, entry.desiredFrameIndex),
      );
    }
    if (!_disposed &&
        !entry.retired &&
        entry.rasterError == null &&
        entry.users.isNotEmpty &&
        entry.rendering == null &&
        entry.inFlightStripStart < 0 &&
        !entry.queuedForRaster) {
      scheduleMicrotask(() {
        if (!_disposed && !entry.retired && entry.users.isNotEmpty) {
          _notifyUsers(entry);
        }
      });
    }
    _pumpPending();
  }

  void _releaseWorker(int shard) {
    final remaining = (_activeWorkerShards[shard] ?? 1) - 1;
    if (remaining == 0) {
      _activeWorkerShards.remove(shard);
    } else {
      _activeWorkerShards[shard] = remaining;
    }
  }

  void _pumpPending() {
    if (_disposed ||
        !cache._enabled ||
        (_highPriorityQueue.isEmpty &&
            _lowPriorityQueue.isEmpty &&
            _evictedPending.isEmpty) ||
        _activeJobs >= _maximumInFlight) {
      return;
    }
    if (_pumpScheduled) return;
    _pumpScheduled = true;
    scheduleMicrotask(() {
      _pumpScheduled = false;
      if (_disposed || !cache._enabled) return;
      while ((_highPriorityQueue.isNotEmpty ||
              _lowPriorityQueue.isNotEmpty ||
              _evictedPending.isNotEmpty) &&
          _activeJobs < _maximumInFlight) {
        final high = _firstDispatchable(_highPriorityQueue);
        final low = high == null ? _firstDispatchable(_lowPriorityQueue) : null;
        final _RasterEntry? entry;
        final Set<_RasterEntry> queue;
        if (high != null) {
          entry = high;
          queue = _highPriorityQueue;
        } else if (low != null) {
          entry = low;
          queue = _lowPriorityQueue;
        } else {
          final evicted = _firstDispatchable(_evictedPending);
          if (evicted == null) break;
          entry = evicted;
          queue = _evictedPending;
        }
        queue.remove(entry);
        entry.queuedForRaster = false;
        entry.queuedHighPriority = false;
        if (entry.retired || entry.rasterError != null || entry.users.isEmpty) {
          continue;
        }
        final idx = entry.pendingStripStart >= 0
            ? entry.pendingStripStart
            : _stripStartFor(entry, entry.desiredFrameIndex);
        final count = entry.pendingStripCount > 0
            ? entry.pendingStripCount
            : _stripCountFor(entry, idx, entry.totalFrames);
        entry.pendingStripStart = -1;
        entry.pendingStripCount = 0;
        final front = entry.rendering;
        final back = entry.background;
        if (idx < 0 ||
            (front != null &&
                _coversStrip(front.start, front.count, idx, count)) ||
            entry.residentStrips.containsKey(idx) ||
            (back != null && _stripContains(back.start, back.count, idx))) {
          continue;
        }
        _dispatchEntryStrip(entry, idx, count);
      }
    });
  }

  _RasterEntry? _firstDispatchable(Set<_RasterEntry> queue) {
    for (final entry in queue) {
      if (_canDispatch(entry)) return entry;
    }
    return null;
  }

  void _notifyUsers(_RasterEntry entry) {
    if (entry.users.length == 1) {
      entry.users.first._rasterReady();
    } else {
      for (final user in entry.users.toList(growable: false)) {
        user._rasterReady();
      }
    }
  }

  void clear({bool clearWorkerMemory = false}) {
    clearPending();
    _activeDiskKeyRefs.clear();
    _activeDiskKeys.clear();
    if (clearWorkerMemory) {
      workerPool.clearMemoryCaches();
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _duplicateFrames.clear();
    _activeDiskKeyRefs.clear();
    _activeDiskKeys.clear();
    clearPending();
    _activeWorkerShards.clear();
    _awaitingImages.clear();
    workerPool.dispose();
  }
}
