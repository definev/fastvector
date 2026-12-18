part of 'player.dart';

final class DefaultRasterCacheScope {
  static FastLottieRasterCache? _shared;
  static int _refCount = 0;
  static Timer? _idleTimer;
  static Duration? _idleGracePeriodOverride;

  static bool _isTestRuntime() {
    if (isFlutterTestEnvironment) return true;
    if (kReleaseMode) return false;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );
    } catch (_) {
      return false;
    }
  }

  static Duration get idleGracePeriod =>
      _idleGracePeriodOverride ??
      (_isTestRuntime() ? Duration.zero : const Duration(seconds: 5));

  static set idleGracePeriod(Duration value) {
    if (value.isNegative) {
      throw ArgumentError.value(
        value,
        'defaultIdleGracePeriod',
        'Must be non-negative',
      );
    }
    _idleGracePeriodOverride = value;
    if (_refCount == 0 && _shared != null) {
      _scheduleOrDisposeIdle();
    }
  }

  static void resetIdleGracePeriod() {
    _idleGracePeriodOverride = null;
    if (_refCount == 0 && _shared != null) {
      _scheduleOrDisposeIdle();
    }
  }

  static FastLottieRasterCache? get current => _shared;

  static bool get isIdle => _refCount == 0;

  static FastLottieRasterCache acquire() {
    _idleTimer?.cancel();
    _idleTimer = null;
    _refCount++;
    return _shared ??= FastLottieRasterCache(
      diskCacheDirectory: FastLottieRasterCache.defaultDiskDirectory,
    );
  }

  static void release() {
    if (_refCount > 0) _refCount--;
    if (_refCount == 0) {
      _scheduleOrDisposeIdle();
    }
  }

  static void _scheduleOrDisposeIdle() {
    _idleTimer?.cancel();
    _idleTimer = null;
    final shared = _shared;
    if (shared == null) return;
    final grace = idleGracePeriod;
    if (grace <= Duration.zero || !shared._hasWarmState) {
      disposeIdleNow();
      return;
    }
    shared._ensureLifecycleObserver();
    _idleTimer = Timer(grace, disposeIdleNow);
  }

  static void disposeIdleNow() {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_refCount != 0) return;
    final shared = _shared;
    _shared = null;
    shared?.dispose();
  }
}

/// Shared double-buffered raster cache for looping animations.
///
/// Renders frames on persistent native isolates or browser workers using a
/// FreeType-style analytic scanline RLE rasterizer, maintains double-buffered
/// GPU textures (`ui.Image`) per deduplicated `(contentKey, size, poster, rate)`,
/// and stores LZ4-compressed BGRA8888 bitstreams in bounded RAM and `.flcache`
/// disk files. [maximumBytes] bounds retained GPU RGBA payload/reservations.
///
/// {@category Choosing a Mode}
class FastLottieRasterCache {
  /// Creates a shared raster cache with adaptive frames per strip by default.
  /// Set [framesPerStrip] to 1 for one frame per buffer, or a larger value for
  /// fixed-size strips. [adaptiveStripBudget] lets those strips shrink under
  /// budget pressure. Null adapts to resolution and budget.
  FastLottieRasterCache({
    this.maximumBytes = 32 * 1024 * 1024,
    this.maximumFrameRate,
    this.maximumPendingFrames = 64,
    this.reservedPosterBytes = 0,
    this.resolutionScale = 1,
    this.maximumInFlight = 8,
    this.disposalBatchSize = 16,
    this.maximumCompressedMemoryBytes = 32 * 1024 * 1024,
    this.maximumDiskBytes = 128 * 1024 * 1024,
    this.framesPerStrip,
    this.adaptiveStripBudget = false,
    this.progressiveFirstFrame = true,
    this.deduplicateImageUploads = true,
    this.allowUiVectorFallback = true,
    this.useHardwareSurfaces = true,
    String? diskCacheDirectory,
    int? workerCount,
  }) {
    _checkResolutionScale(resolutionScale);
    if (maximumFrameRate case final rate?) {
      _checkPositiveFinite(rate, 'maximumFrameRate');
    }
    RangeError.checkNotNegative(maximumBytes, 'maximumBytes');
    RangeError.checkNotNegative(
      maximumCompressedMemoryBytes,
      'maximumCompressedMemoryBytes',
    );
    RangeError.checkNotNegative(maximumDiskBytes, 'maximumDiskBytes');
    RangeError.checkValueInInterval(
      reservedPosterBytes,
      0,
      maximumBytes,
      'reservedPosterBytes',
    );
    _checkPositiveFinite(maximumPendingFrames, 'maximumPendingFrames');
    _checkPositiveFinite(maximumInFlight, 'maximumInFlight');
    _checkPositiveFinite(disposalBatchSize, 'disposalBatchSize');
    if (framesPerStrip case final frames?) {
      _checkPositiveFinite(frames, 'framesPerStrip');
    }
    if (workerCount != null) _checkPositiveFinite(workerCount, 'workerCount');
    _coordinator = _RasterCoordinator(
      this,
      diskCacheDirectory: diskCacheDirectory,
      workerCount: workerCount,
    );
  }

  /// Budget for retained raster bytes and reserved buffer space.
  final int maximumBytes;

  /// Maximum number of raster requests waiting in the queue.
  final int maximumPendingFrames;

  /// Maximum number of outstanding render and image decode jobs.
  final int maximumInFlight;
  int? _inFlightLimit;

  /// Temporarily caps new jobs while the caller is busy, leaving in-flight
  /// work intact. Pass null to restore [maximumInFlight].
  int? get inFlightLimit => _inFlightLimit;
  set inFlightLimit(int? value) {
    if (value != null) {
      RangeError.checkValueInInterval(value, 1, maximumInFlight);
    }
    if (_inFlightLimit == value) return;
    _inFlightLimit = value;
    _coordinator._pumpPending();
  }

  /// Base number of retired images disposed in one batch.
  final int disposalBatchSize;

  /// Total compressed frame memory budget across worker shards.
  final int maximumCompressedMemoryBytes;

  /// Maximum retained disk cache size in bytes; zero disables disk storage.
  final int maximumDiskBytes;

  /// Maximum frames packed vertically into each buffer.
  /// One uses a single frame; null adapts to resolution and memory budget.
  final int? framesPerStrip;

  /// Allows configured strips to shrink to fit more active animations.
  /// Has no effect when [framesPerStrip] is null or one.
  final bool adaptiveStripBudget;

  /// Render only the requested sample before starting normal strip playback.
  /// Enabled by default. Set false for full-strip startup. Clips fitting in a
  /// single strip keep their one-upload full-loop path.
  final bool progressiveFirstFrame;

  /// Reuses an entry's current front or back GPU texture via `ui.Image.clone()`
  /// when a worker delivers an identical 64-bit content fingerprint.
  ///
  /// Retains no pixel buffers on the UI isolate; matching is probabilistic
  /// (~2^-64 collision rate per strip transition), not byte-for-byte.
  /// Set false to disable fingerprinting and always upload decoded buffers.
  final bool deduplicateImageUploads;

  /// When false, cold frames waiting for worker delivery do not fall back to
  /// synchronous vector rasterization on the Flutter UI thread.
  final bool allowUiVectorFallback;

  /// When true on supported Android devices (API 29+), streams rasterized
  /// frames directly from worker threads into zero-copy `HardwareBuffer`
  /// textures (`ImageTextureEntry` + `ANativeWindow`), avoiding
  /// `ui.decodeImageFromPixels`, `ImmutableBuffer` copies, and Vulkan VMA churn.
  final bool useHardwareSurfaces;

  /// Number of image uploads avoided by reusing a texture with a matching
  /// 64-bit content fingerprint.
  int get skippedImageUploads => _coordinator.skippedImageUploads;

  /// Keeps space available for one-frame posters while animated clips are pinned.
  final int reservedPosterBytes;

  /// Fixed scale relative to the fitted physical size, including DPR.
  final double resolutionScale;

  static final Paint _paintNone = Paint()..filterQuality = FilterQuality.none;
  static final Paint _paintLow = Paint()..filterQuality = FilterQuality.low;
  static final Paint _paintMedium = Paint()
    ..filterQuality = FilterQuality.medium;
  static final Paint _paintHigh = Paint()..filterQuality = FilterQuality.high;

  Paint _paintForScale(double effectiveScale, [FilterQuality? override]) {
    if (override != null) {
      return switch (override) {
        FilterQuality.none => _paintNone,
        FilterQuality.low => _paintLow,
        FilterQuality.medium => _paintMedium,
        FilterQuality.high => _paintHigh,
      };
    }
    return effectiveScale < 1 ? _paintLow : _paintNone;
  }

  late final _RasterCoordinator _coordinator;

  /// Optional temporal quality limit. Null preserves source FPS.
  final double? maximumFrameRate;
  final _entries = <(String, Size, bool, int), _RasterEntry>{};
  final _unpinnedAnims = LinkedHashSet<_RasterEntry>.identity();
  final _unpinnedPosters = LinkedHashSet<_RasterEntry>.identity();
  final _demotableEntries = LinkedHashSet<_RasterEntry>.identity();
  final _parkedStrips = LinkedHashSet<_StripBuffer>.identity();
  final _disposalQueue = <ui.Image>[];
  int _disposalHead = 0, _deadBytes = 0;
  bool _disposed = false, _disposalScheduled = false;
  Timer? _idleDisposalTimer;
  int _frameUploadedBytes = 0, _frameUploadedImages = 0;
  final _disposalWatch = Stopwatch();
  _RasterCacheLifecycleObserver? _lifecycleObserver;
  int _touchSeq = 0;
  bool _enabled = true;
  int _parkedBytes = 0;
  int _residentStripHits = 0;
  int _surfaceGpuBytes = 0;
  int _hardwareSurfaceEntries = 0;
  int _surfacePresents = 0;

  /// Whether the cache accepts raster requests.
  bool get enabled => _enabled;

  /// Enables request handling or drops pending work when disabled.
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      _coordinator.clearPending(notifyInFlight: true);
    }
  }

  /// Attaches or replaces the `.flcache` directory for raster disk caching.
  void attachDiskDirectory(String? directoryPath) {
    _coordinator.workerPool.attachDiskDirectory(directoryPath);
  }

  static String? _defaultDiskDirectory;

  /// Optional directory for widgets using the default shared raster pipeline.
  static String? get defaultDiskDirectory => _defaultDiskDirectory;
  static set defaultDiskDirectory(String? value) {
    _defaultDiskDirectory = value;
    DefaultRasterCacheScope.current?.attachDiskDirectory(value);
  }

  /// Grace period before tearing down the shared default raster cache once all
  /// mounted [FastLottie] widgets using it are disposed.
  ///
  /// Defaults to 5 seconds in application builds and [Duration.zero] under
  /// `flutter test` so widget tests never leave pending timers.
  static Duration get defaultIdleGracePeriod =>
      DefaultRasterCacheScope.idleGracePeriod;
  static set defaultIdleGracePeriod(Duration value) {
    DefaultRasterCacheScope.idleGracePeriod = value;
  }

  /// Immediately disposes the shared default raster cache if no widgets hold a
  /// lease on it.
  static void disposeIdleDefaultCache() {
    DefaultRasterCacheScope.disposeIdleNow();
  }

  @visibleForTesting
  /// Resets [defaultIdleGracePeriod] back to its environment default.
  static void debugResetDefaultIdleGracePeriod() {
    DefaultRasterCacheScope.resetIdleGracePeriod();
  }

  bool get _hasWarmState =>
      !_disposed && (_coordinator.workerPool.isStarted || _entries.isNotEmpty);

  int _reserved = 0, _bytes = 0;
  int _hits = 0, _misses = 0, _renderedFrames = 0;

  /// Number of lookups that found the requested raster sample.
  int get hits => _hits;

  /// Number of lookups without the requested sample, including admission misses.
  int get misses => _misses;

  /// Number of frames installed in the retained image buffers.
  int get renderedFrames => _renderedFrames;
  int _vectorRasterizedFrames = 0, _compressedCacheHits = 0, _bufferSwaps = 0;
  int _workerRenderMicros = 0,
      _nativeKernelCalls = 0,
      _isolateTransferBytes = 0;
  final _decodeMicros = fastlottieTelemetryEnabled ? <int>[] : const <int>[];
  int _posterWeight = 0,
      _unpinnedAnimBytes = 0,
      _unpinnedPosterBytes = 0,
      _totalDemotableBytes = 0,
      _unpinnedAnimDemotableBytes = 0;
  int _admissionGeneration = 0, _admissionAttempts = 0;
  @visibleForTesting
  /// Number of attempts to admit new or existing entries.
  int get debugAdmissionAttempts => _admissionAttempts;
  @visibleForTesting
  /// Number of unpinned cached entries (entries without active players).
  int get debugUnpinnedEntries =>
      _unpinnedAnims.length + _unpinnedPosters.length;
  @visibleForTesting
  /// Number of retired images waiting for disposal.
  int get debugPendingDisposals => _disposalQueue.length - _disposalHead;
  @visibleForTesting
  /// Estimated bytes of retired images waiting in the deferred disposal queue.
  int get debugDeadBytes => _deadBytes;
  @visibleForTesting
  /// Number of currently active raster jobs.
  int get debugInFlightCaptures => _coordinator.activeJobCount;
  @visibleForTesting
  /// Number of requests dispatched to workers.
  int get debugWorkerDispatches => workerDispatches;
  @visibleForTesting
  /// Number of scene registrations tracked across workers.
  int get debugRegisteredWorkerScenes =>
      _coordinator.workerPool.registeredSceneCount;
  @visibleForTesting
  /// Current strip size for the player's raster entry, if admitted.
  int? debugEntryFramesPerStrip(FastLottiePlayer player) =>
      player._rasterEntry?.framesPerStrip;
  @visibleForTesting
  /// The currently shared default widget cache, if acquired.
  static FastLottieRasterCache? get debugSharedDefaultCache =>
      DefaultRasterCacheScope.current;

  @visibleForTesting
  /// Completes once any active asynchronous disk-cache directory scan finishes.
  Future<void> get debugDiskScanReady =>
      _coordinator.workerPool.debugDiskScanReady;
  @visibleForTesting
  /// Records a synthetic diagnostic error for unit tests.
  void debugRecordError(Object error) {
    _lastError = error;
  }

  @visibleForTesting
  /// Injects a deterministic worker error for [contentKey] in unit tests.
  set debugFailContentKey(String? contentKey) {
    _coordinator.workerPool.debugFailContentKey = contentKey;
  }

  Object? _lastError;

  /// The most recent raster pipeline error observed by any entry, if any.
  Object? get lastError => _lastError;

  /// Total raster buffer bytes reserved for admitted entries and parked strips.
  int get reservedBytes => _reserved + _parkedBytes;

  /// GPU bytes currently retained in parked resident loop strips.
  int get parkedGpuBytes => _parkedBytes;

  /// Number of frame lookups satisfied directly from resident parked GPU strips.
  int get residentStripHits => _residentStripHits;

  bool get _canParkStrips => framesPerStrip == null;

  /// Estimated bytes of raster pixel payload retained by live entries.
  int get bytes => _bytes + _surfaceGpuBytes;

  /// Alias for [bytes]; engine and GPU overhead are excluded.
  int get gpuBytes => _bytes + _surfaceGpuBytes;

  /// Estimated GPU bytes held by live Android zero-copy hardware surfaces.
  int get surfaceGpuBytes => _surfaceGpuBytes;

  /// Number of entries currently backed by an active hardware surface texture.
  int get hardwareSurfaceEntries => _hardwareSurfaceEntries;

  /// Total frames presented directly to hardware surfaces from worker threads.
  int get surfacePresents => _surfacePresents;

  /// Whether Android zero-copy hardware surfaces are active for this cache.
  bool get isHardwareSurfaceActive =>
      useHardwareSurfaces && _HardwareSurfaceBridge.isSupported;

  /// Reported compressed frame bytes retained by the workers.
  int get compressedRamBytes => _coordinator.workerPool.compressedRamBytes;

  /// Bytes tracked in the disk raster cache.
  int get diskBytes => _coordinator.workerPool.diskBytes;

  /// Number of browser workers handling raster jobs for this cache.
  int get browserWorkers => _coordinator.workerPool.browserWorkers;

  /// Browser workers that loaded the standalone C Wasm kernels.
  int get browserWasmWorkers => _coordinator.workerPool.browserWasmWorkers;

  /// Total raster requests dispatched to worker shards.
  int get workerDispatches => _coordinator.workerPool.debugDispatchCount;

  /// Frames rasterized by workers from their scene geometry.
  int get vectorRasterizedFrames => _vectorRasterizedFrames;

  /// Frames served from the worker frame cache.
  int get compressedCacheHits => _compressedCacheHits;

  /// Number of front buffer replacements or swaps.
  int get bufferSwaps => _bufferSwaps;

  /// Cumulative software scene-render time measured inside worker isolates.
  int get workerRenderMicros => _workerRenderMicros;

  /// Native/Wasm kernel transitions made by vector-rendered frames.
  int get nativeKernelCalls => _nativeKernelCalls;

  /// BGRA bytes transferred from raster workers to the UI isolate.
  int get isolateTransferBytes => _isolateTransferBytes;

  /// Rolling p95 latency of the latest 128 `decodeImageFromPixels` uploads.
  int get decodeImageP95Micros {
    if (!fastlottieTelemetryEnabled || _decodeMicros.isEmpty) return 0;
    final sorted = List<int>.from(_decodeMicros)..sort();
    return sorted[((sorted.length * 95 + 99) ~/ 100 - 1).clamp(
      0,
      sorted.length - 1,
    )];
  }

  void _recordDecodeMicros(int micros) {
    if (!fastlottieTelemetryEnabled) return;
    if (_decodeMicros.length == 128) _decodeMicros.removeAt(0);
    _decodeMicros.add(micros);
  }

  /// Number of admitted raster cache entries.
  int get entries => _entries.length;

  /// Number of queued and active raster jobs.
  int get pendingFrames => _coordinator.pendingCount;

  double _step(FastLottieComposition c, [double? playerMaxFrameRate]) {
    final limit = playerMaxFrameRate ?? maximumFrameRate;
    return limit == null ? 1 : math.max(1.0, c.frameRate / limit);
  }

  int _rateKey(FastLottieComposition c, double? playerMaxFrameRate) {
    final limit = playerMaxFrameRate ?? maximumFrameRate;
    if (limit == null || limit >= c.frameRate) return 0;
    return (limit * 1000).round();
  }

  static int _hardwareSurfaceBytes(int pw, int ph) =>
      pw * ph * 4 * _HardwareSurfaceBridge.ringSlots;

  bool _wantsHardwareSurface({
    required bool poster,
    required bool isStatic,
    required int count,
  }) =>
      useHardwareSurfaces &&
      _HardwareSurfaceBridge.isSupported &&
      !poster &&
      !isStatic &&
      count > 1;

  static int _stripBufferBytes(int pw, int ph, int k) =>
      pw * (k * ph + k - 1) * 4;

  static int _entryWeightForStrip(int pw, int ph, int count, int k) {
    final buffers = count <= k ? 1 : 2;
    return _stripBufferBytes(pw, ph, k) * buffers;
  }

  static int _stepDownFramesPerStrip(int pw, int ph, int count, int currentK) {
    if (currentK <= 1) return 1;
    final currentWeight = _entryWeightForStrip(pw, ph, count, currentK);
    var next = math.max(1, currentK ~/ 2);
    // Avoid stepping from a 1-buffer full-clip strip (e.g. K=4, count<=4) to
    // a 2-buffer smaller strip (K=2) that frees only 1px gutter row (~4*pw B).
    if (next > 1 &&
        currentWeight - _entryWeightForStrip(pw, ph, count, next) <
            pw * ph * 4) {
      next = math.max(1, next ~/ 2);
    }
    return next;
  }

  int _resolveFramesPerStrip(int pw, int ph, int count, {int? entryBudget}) {
    if (count <= 1) return 1;
    final maxByHeight = ph > 0 ? math.max(1, (4096 + 1) ~/ (ph + 1)) : 1;
    final configured = framesPerStrip;
    final frameBytes = pw * ph * 4;
    var targetK =
        configured ??
        switch (frameBytes) {
          <= 64 * 1024 => count <= 6 ? count : 4,
          <= 256 * 1024 => 4,
          <= 1024 * 1024 => 2,
          _ => 1,
        };
    targetK = math.min(targetK, math.min(count, maxByHeight));
    if (configured != null && !adaptiveStripBudget) return targetK;
    final budget = entryBudget != null
        ? math.min(maximumBytes, math.max(0, entryBudget))
        : maximumBytes;
    while (targetK > 1) {
      if (_entryWeightForStrip(pw, ph, count, targetK) <= budget) break;
      targetK = _stepDownFramesPerStrip(pw, ph, count, targetK);
    }
    return targetK;
  }

  _RasterEntry? _acquire(
    FastLottiePlayer player,
    Size size, {
    bool allowHardwareSurface = true,
  }) {
    if (_disposed) return null;
    _ensureLifecycleObserver();
    if (fastlottieTelemetryEnabled) _admissionAttempts++;
    final c = player.composition;
    final poster = player.isPoster;
    final step = poster || c.isStatic ? 1.0 : _step(c, player.maximumFrameRate);
    final rateKey = poster || c.isStatic
        ? 0
        : _rateKey(c, player.maximumFrameRate);
    final key = (c.contentKey, size, poster, rateKey);
    var entry = _entries[key];
    if (entry != null) {
      final wasUnpinned = entry.users.isEmpty;
      if (wasUnpinned) {
        if (poster) {
          if (_unpinnedPosters.remove(entry)) {
            _unpinnedPosterBytes -= entry.weight;
          }
        } else {
          if (_unpinnedAnims.remove(entry)) {
            _unpinnedAnimBytes -= entry.weight;
            _unpinnedAnimDemotableBytes -= entry.demotableBytes;
          }
        }
      }
      entry.lastTouched = ++_touchSeq;
      entry.users.add(player);
      if (wasUnpinned) _coordinator.onEntryPinned(entry);
      return entry;
    }

    final count = c.isStatic || poster
        ? 1
        : math.max(1, ((c.endFrame - c.startFrame) / step).ceil());
    final pw = size.width.ceil();
    final ph = size.height.ceil();
    final minWeight = c.isStatic || poster || count <= 1
        ? pw * ph * 4
        : _entryWeightForStrip(pw, ph, count, 1);
    if (minWeight > maximumBytes) return null;

    final int pinnedAnimBytes = _reserved - _posterWeight - _unpinnedAnimBytes;
    final int pinnedPosterBytes = _posterWeight - _unpinnedPosterBytes;
    final int pinnedTotal = poster
        ? pinnedAnimBytes + pinnedPosterBytes
        : pinnedAnimBytes +
              math.max<int>(pinnedPosterBytes, reservedPosterBytes);
    final int pinnedHeadroom = math.max<int>(0, maximumBytes - pinnedTotal);
    final int pinnedCount =
        _entries.length - _unpinnedAnims.length - _unpinnedPosters.length;
    var entryBudget = pinnedHeadroom;
    if (pinnedCount >= 4 && pinnedTotal >= maximumBytes ~/ 2) {
      final nonPosterCeiling = math.max<int>(
        0,
        maximumBytes - (poster ? 0 : reservedPosterBytes),
      );
      final fairShare = nonPosterCeiling ~/ (pinnedCount + 1);
      if (fairShare < entryBudget) entryBudget = fairShare;
    }

    final wantHw =
        allowHardwareSurface &&
        _wantsHardwareSurface(
          poster: poster,
          isStatic: c.isStatic,
          count: count,
        );
    final hwWeight = wantHw ? _hardwareSurfaceBytes(pw, ph) : 0;
    final useHw =
        wantHw &&
        hwWeight <= maximumBytes &&
        hwWeight <= math.max<int>(minWeight, entryBudget);
    final effectiveStrip = useHw || c.isStatic || poster || count <= 1
        ? 1
        : _resolveFramesPerStrip(
            pw,
            ph,
            count,
            entryBudget: math.max<int>(minWeight, entryBudget),
          );
    final weight = useHw
        ? hwWeight
        : (c.isStatic || poster || count <= 1
              ? minWeight
              : _entryWeightForStrip(pw, ph, count, effectiveStrip));
    if (weight > maximumBytes) return null;

    bool fits() =>
        _reserved + _parkedBytes + weight <=
        maximumBytes -
            (poster ? 0 : math.max(0, reservedPosterBytes - _posterWeight));

    if (!fits()) {
      // First reclaim parked resident loop strips (cheaper than evicting entries
      // or demoting active strip heights) before checking feasibility.
      while (!fits() && _parkedStrips.isNotEmpty) {
        _evictParkedStrip(_parkedStrips.first);
      }
    }
    if (!fits()) {
      // O(1) feasibility check accounting for both unpinned eviction and
      // adaptive strip demotion (K -> K~/2 -> 1) before modifying any entry.
      final pinnedDemotableBytes =
          _totalDemotableBytes - _unpinnedAnimDemotableBytes;
      if (pinnedTotal - pinnedDemotableBytes + weight > maximumBytes) {
        return null;
      }
      while (!fits()) {
        final anim = _unpinnedAnims.isNotEmpty ? _unpinnedAnims.first : null;
        final post =
            (poster || _posterWeight > reservedPosterBytes) &&
                _unpinnedPosters.isNotEmpty
            ? _unpinnedPosters.first
            : null;
        late final _RasterEntry victim;
        if (anim != null && post != null) {
          victim = anim.lastTouched <= post.lastTouched ? anim : post;
        } else if (anim != null) {
          victim = anim;
        } else if (post != null) {
          victim = post;
        } else {
          break;
        }
        _evict(victim);
      }
      while (!fits() && _demotableEntries.isNotEmpty) {
        _demoteEntry(_demotableEntries.first);
      }
    }
    if (!fits()) return null;
    final sourceFrames = c.isStatic ? 1 : math.max(1, c.frameCount);
    final entryMinWeight =
        useHw || framesPerStrip == null || adaptiveStripBudget
        ? math.min(weight, minWeight)
        : weight;
    entry = _RasterEntry(
      key,
      weight,
      entryMinWeight,
      poster,
      totalFrames: count,
      sourceFrames: sourceFrames,
      framesPerStrip: effectiveStrip,
      frameStep: step,
      entryKey: formatBitstreamEntryKey(c.contentKey, pw, ph, sourceFrames),
      useHardwareSurface: useHw,
    )..lastTouched = ++_touchSeq;
    _entries[key] = entry;
    _reserved += weight;
    if (poster) _posterWeight += weight;
    final demotable = entry.demotableBytes;
    if (demotable > 0) {
      _demotableEntries.add(entry);
      _totalDemotableBytes += demotable;
    }
    entry.users.add(player);
    _coordinator.onEntryPinned(entry);
    return entry;
  }

  /// Converts an entry that reserved a hardware surface (e.g. during
  /// cache-only `prewarm`) into a standard `ui.Image` Mini-Strip entry when its
  /// first actual renderer is `Canvas.draw` (`FastLottiePlayer.draw`) rather
  /// than a `FastLottie` widget `TextureLayer`. Prevents `player.draw()` from
  /// getting stuck at `K=1` ping-pong while holding unused 3x/4x surface quota.
  void _convertUnusedSurfaceToStrip(_RasterEntry entry) {
    if (!entry.useHardwareSurface ||
        entry.textureId != null ||
        entry.surfaceHasFrame ||
        entry.surfaceCreating ||
        entry.retired) {
      return;
    }
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final count = entry.totalFrames;
    final poster = entry.poster;
    final posterReserve = poster
        ? 0
        : math.max(0, reservedPosterBytes - _posterWeight);
    final availableHeadroom =
        math.max<int>(
          0,
          maximumBytes - posterReserve - _reserved - _parkedBytes,
        ) +
        entry.weight;
    final pinnedCount =
        _entries.length - _unpinnedAnims.length - _unpinnedPosters.length;
    var entryBudget = availableHeadroom;
    if (pinnedCount >= 4 && _reserved >= maximumBytes ~/ 2) {
      final nonPosterCeiling = math.max<int>(0, maximumBytes - posterReserve);
      final fairShare = nonPosterCeiling ~/ math.max(1, pinnedCount);
      if (fairShare < entryBudget) entryBudget = fairShare;
    }
    final minWeight = entry.minWeight;
    final newK = poster || count <= 1
        ? 1
        : _resolveFramesPerStrip(
            pw,
            ph,
            count,
            entryBudget: math.max<int>(minWeight, entryBudget),
          );
    final candidateWeight = newK == 1
        ? minWeight
        : _entryWeightForStrip(pw, ph, count, newK);
    final effectiveK = candidateWeight <= availableHeadroom ? newK : 1;
    final newWeight = effectiveK == 1 ? minWeight : candidateWeight;

    final oldWeight = entry.weight;
    final oldDemotable = entry.demotableBytes;
    entry.useHardwareSurface = false;
    entry.framesPerStrip = effectiveK;
    entry.weight = newWeight;
    final newDemotable = entry.demotableBytes;
    final diffWeight = oldWeight - newWeight;
    final diffDemotable = oldDemotable - newDemotable;

    _reserved -= diffWeight;
    _totalDemotableBytes -= diffDemotable;
    if (entry.users.isEmpty && !poster) {
      _unpinnedAnimBytes -= diffWeight;
      _unpinnedAnimDemotableBytes -= diffDemotable;
    }
    _demotableEntries.remove(entry);
    if (newDemotable > 0) {
      _demotableEntries.add(entry);
    }
  }

  void _demoteEntry(_RasterEntry entry) {
    if (entry.useHardwareSurface) {
      final newWeight = entry.minWeight;
      final oldDemotable = entry.demotableBytes;
      final diffWeight = entry.weight - newWeight;
      entry.useHardwareSurface = false;
      entry.surfaceFailed = true;
      entry.stripGeneration++;
      entry.weight = newWeight;
      entry.framesPerStrip = 1;
      _reserved -= diffWeight;
      _totalDemotableBytes -= oldDemotable;
      if (entry.users.isEmpty && !entry.poster) {
        _unpinnedAnimBytes -= diffWeight;
        _unpinnedAnimDemotableBytes -= oldDemotable;
      }
      _demotableEntries.remove(entry);
      _coordinator.disposeEntrySurface(entry, immediate: true);
      _coordinator.onEntryDemoted(entry);
      if (entry.users.isNotEmpty) {
        var deferred = false;
        try {
          if (SchedulerBinding.instance.schedulerPhase ==
              SchedulerPhase.persistentCallbacks) {
            SchedulerBinding.instance.addPostFrameCallback((_) {
              if (!_disposed && !entry.retired && entry.users.isNotEmpty) {
                _coordinator._notifyUsers(entry);
              }
            });
            SchedulerBinding.instance.ensureVisualUpdate();
            deferred = true;
          }
        } on FlutterError {
          // Binding not initialized; fall through to microtask.
        }
        if (!deferred) {
          scheduleMicrotask(() {
            if (!_disposed && !entry.retired && entry.users.isNotEmpty) {
              _coordinator._notifyUsers(entry);
            }
          });
        }
      }
      return;
    }
    final pw = entry.key.$2.width.toInt();
    final ph = entry.key.$2.height.toInt();
    final oldK = entry.framesPerStrip;
    final newK = _stepDownFramesPerStrip(pw, ph, entry.totalFrames, oldK);
    final newWeight = newK == 1
        ? entry.minWeight
        : _entryWeightForStrip(pw, ph, entry.totalFrames, newK);

    final oldDemotable = entry.demotableBytes;
    final newDemotable = newK > 1
        ? math.max(0, newWeight - entry.minWeight)
        : 0;
    final diffWeight = entry.weight - newWeight;
    final diffDemotable = oldDemotable - newDemotable;

    entry.stripGeneration++;
    entry.weight = newWeight;
    entry.framesPerStrip = newK;
    _reserved -= diffWeight;
    _totalDemotableBytes -= diffDemotable;
    if (entry.users.isEmpty && !entry.poster) {
      _unpinnedAnimBytes -= diffWeight;
      _unpinnedAnimDemotableBytes -= diffDemotable;
    }

    _demotableEntries.remove(entry);
    if (newK > 1 && newDemotable > 0) {
      _demotableEntries.add(entry);
    }

    _clearEntryParkedStrips(entry);

    final bg = entry.background;
    if (bg != null) {
      final bgImg = bg.image;
      if (bgImg != null) {
        final bBytes = bg.byteSize;
        _bytes -= bBytes;
        _enqueueDisposal(bgImg, bBytes);
      }
      entry.background = null;
    }

    final front = entry.rendering;
    if (front != null) {
      final fBytes = front.byteSize;
      // The retained front must fit in one buffer so lookahead can use the other.
      if (fBytes > _stripBufferBytes(pw, ph, newK)) {
        final frontImg = front.image;
        if (frontImg != null) {
          _bytes -= fBytes;
          _enqueueDisposal(frontImg, fBytes);
        }
        entry.rendering = null;
        entry.lastRenderingSlot = 0;
      }
    }

    _coordinator.onEntryDemoted(entry);
  }

  void _releaseFailedEntryResources(_RasterEntry entry) {
    _clearEntryParkedStrips(entry);
    final bg = entry.background;
    if (bg != null) {
      final bgImg = bg.image;
      if (bgImg != null) {
        final bBytes = bg.byteSize;
        _bytes -= bBytes;
        _enqueueDisposal(bgImg, bBytes);
      }
      entry.background = null;
    }
    final front = entry.rendering;
    if (front != null) {
      final frontImg = front.image;
      if (frontImg != null) {
        final fBytes = front.byteSize;
        _bytes -= fBytes;
        _enqueueDisposal(frontImg, fBytes);
      }
      entry.rendering = null;
      entry.lastRenderingSlot = 0;
    }
    final oldWeight = entry.weight;
    final oldDemotable = entry.demotableBytes;
    if (oldWeight > 0 || oldDemotable > 0) {
      _reserved -= oldWeight;
      if (entry.poster) _posterWeight -= oldWeight;
      _totalDemotableBytes -= oldDemotable;
      if (entry.users.isEmpty) {
        if (entry.poster) {
          _unpinnedPosterBytes -= oldWeight;
        } else {
          _unpinnedAnimBytes -= oldWeight;
          _unpinnedAnimDemotableBytes -= oldDemotable;
        }
      }
      entry.weight = 0;
      entry.framesPerStrip = 1;
      _demotableEntries.remove(entry);
    }
  }

  void _release(FastLottiePlayer player) {
    final entry = player._rasterEntry;
    if (entry == null) return;
    entry.users.remove(player);
    player._rasterEntry = null;
    player._completePrewarmWaiters();
    if (entry.users.isNotEmpty || entry.retired) return;
    _coordinator.onEntryUnpinned(entry);
    if (entry.rasterError != null) {
      _evict(entry);
      return;
    }
    _admissionGeneration++;
    entry.lastTouched = ++_touchSeq;
    if (entry.poster) {
      if (_unpinnedPosters.add(entry)) _unpinnedPosterBytes += entry.weight;
    } else {
      if (_unpinnedAnims.add(entry)) {
        _unpinnedAnimBytes += entry.weight;
        _unpinnedAnimDemotableBytes += entry.demotableBytes;
      }
    }
    _coordinator.onEntryReleased(entry);
    _coordinator.disposeEntrySurface(entry);
  }

  (_StripBuffer?, _RasterEntry?, int) _lookup(
    FastLottiePlayer player,
    Size size,
    double relative, {
    required bool requestRaster,
  }) =>
      _coordinator.lookup(player, size, relative, requestRaster: requestRaster);

  static Size _rasterPixelSize(Size rawPixels) => Size(
    math.max(1, (rawPixels.width - 1e-4).ceil()).toDouble(),
    math.max(1, (rawPixels.height - 1e-4).ceil()).toDouble(),
  );

  void _prewarm(FastLottiePlayer player, Size size) {
    if (_disposed || !_enabled) return;
    _ensureLifecycleObserver();
    _coordinator.prewarm(player, size);
  }

  void _ensureLifecycleObserver() {
    if (_disposed || _lifecycleObserver != null) return;
    try {
      if (SchedulerBinding.instance case final WidgetsBinding binding) {
        final observer = _RasterCacheLifecycleObserver(this);
        binding.addObserver(observer);
        _lifecycleObserver = observer;
      }
    } on FlutterError {
      // Flutter binding is not initialized yet; retry on next cache use.
    }
  }

  void _onDrawImageError(FastLottiePlayer player, Object error) {
    _lastError = error;
    final entry = player._rasterEntry;
    if (entry != null && !entry.retired) {
      entry.rasterError = error;
      // Defer eviction out of CustomPainter.paint() so invalidation notifications
      // never call markNeedsPaint() reentrantly during a paint pass.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && !entry.retired) _evict(entry);
      });
      SchedulerBinding.instance.ensureVisualUpdate();
    }
  }

  int get _liveFootprint => math.max(_reserved + _parkedBytes, _bytes);

  void _evictParkedStrip(_StripBuffer strip, {bool immediateDispose = false}) {
    final owner = strip.owner;
    if (owner != null && identical(owner.residentStrips[strip.start], strip)) {
      owner.residentStrips.remove(strip.start);
      owner.parkedBytes -= strip.byteSize;
    }
    if (_parkedStrips.remove(strip)) {
      _parkedBytes -= strip.byteSize;
    }
    final img = strip.image;
    if (img != null) {
      final imgBytes = strip.byteSize;
      _bytes -= imgBytes;
      if (immediateDispose || _disposed) {
        img.dispose();
      } else {
        _enqueueDisposal(img, imgBytes);
      }
    }
  }

  void _clearEntryParkedStrips(
    _RasterEntry entry, {
    bool immediateDispose = false,
  }) {
    if (entry.residentStrips.isEmpty) return;
    final strips = entry.residentStrips.values.toList(growable: false);
    entry.residentStrips.clear();
    entry.parkedBytes = 0;
    for (final strip in strips) {
      if (_parkedStrips.remove(strip)) {
        _parkedBytes -= strip.byteSize;
      }
      final img = strip.image;
      if (img != null) {
        final imgBytes = strip.byteSize;
        _bytes -= imgBytes;
        if (immediateDispose || _disposed) {
          img.dispose();
        } else {
          _enqueueDisposal(img, imgBytes);
        }
      }
    }
  }

  void _evictAllParkedStrips({bool immediateDispose = false}) {
    while (_parkedStrips.isNotEmpty) {
      _evictParkedStrip(
        _parkedStrips.first,
        immediateDispose: immediateDispose,
      );
    }
  }

  _StripBuffer? _takeParkedStrip(_RasterEntry entry, int stripStart) {
    final strip = entry.residentStrips.remove(stripStart);
    if (strip == null) return null;
    entry.parkedBytes -= strip.byteSize;
    if (_parkedStrips.remove(strip)) {
      _parkedBytes -= strip.byteSize;
    }
    return strip;
  }

  /// Parks a displaced full-grid strip into [entry.residentStrips] when this
  /// entry's estimated full loop fits in spare GPU headroom (scan-resistant so
  /// huge streaming clips never pollute the resident pool or evict small loops).
  /// Otherwise releases the strip's GPU texture into the deferred disposal queue.
  void _parkOrDisposeStrip(_RasterEntry entry, _StripBuffer? strip) {
    if (strip == null) return;
    final img = strip.image;
    if (img == null) return;
    final stripBytes = strip.byteSize;

    final alignedGrid =
        strip.count > 0 &&
        (entry.framesPerStrip <= 1 ||
            (strip.start % entry.framesPerStrip == 0 &&
                strip.count ==
                    math.min(
                      entry.framesPerStrip,
                      entry.totalFrames - strip.start,
                    )));
    if (!_canParkStrips ||
        _disposed ||
        entry.retired ||
        entry.poster ||
        entry.totalFrames <= entry.framesPerStrip ||
        !alignedGrid) {
      _bytes -= stripBytes;
      _enqueueDisposal(img, stripBytes);
      return;
    }

    // Scan-resistance & non-thrashing admission: estimate remaining GPU bytes
    // needed to complete this entry's full resident loop. Never evict parked
    // strips belonging to another pinned entry — only consume unused headroom
    // or parked strips from unpinned entries. This prevents multiple active
    // streaming loops from evicting each other's parked strips for 0 hits.
    final stripCountTotal =
        (entry.totalFrames + entry.framesPerStrip - 1) ~/ entry.framesPerStrip;
    final extraStripsNeeded = math.max(0, stripCountTotal - 1);
    final avgStripBytes = entry.residentStrips.isEmpty
        ? stripBytes
        : ((entry.parkedBytes + stripBytes) ~/
              (entry.residentStrips.length + 1));
    final posterReserve = math.max(0, reservedPosterBytes - _posterWeight);
    final maxAllowedTotal = maximumBytes - posterReserve;
    // Cap the resident GPU strip pool to at most 1/3 of the cache budget
    // (capped at 16 MiB) so parked RGBA textures keep small/hero loops 100%
    // GPU-resident without inflating Mali/Adreno Vulkan PSS or squeezing
    // active streaming buffers into urgent disposal pressure.
    final maxParkedPool = math.min(maximumBytes ~/ 3, 16 * 1024 * 1024);
    final freeInTotal = math.max(0, maxAllowedTotal - _reserved - _parkedBytes);
    final freeInPool = math.max(0, maxParkedPool - _parkedBytes);
    final freeNow = math.min(freeInTotal, freeInPool);

    var unpinnedParked = 0;
    for (final s in _parkedStrips) {
      final owner = s.owner;
      if (owner == null || owner.users.isEmpty) {
        unpinnedParked += s.byteSize;
      }
    }
    final availableHeadroom = freeNow + unpinnedParked;
    final existing = entry.residentStrips[strip.start];
    final existingBytes = existing?.byteSize ?? 0;
    final remainingStrips = math.max(
      1,
      extraStripsNeeded -
          (entry.residentStrips.length - (existing != null ? 1 : 0)),
    );
    final remainingLoopBytes = remainingStrips * avgStripBytes;

    if (extraStripsNeeded <= 0 ||
        stripBytes > availableHeadroom + existingBytes ||
        remainingLoopBytes > availableHeadroom + existingBytes) {
      _bytes -= stripBytes;
      _enqueueDisposal(img, stripBytes);
      return;
    }

    final previous = entry.residentStrips.remove(strip.start);
    if (previous != null) {
      entry.parkedBytes -= previous.byteSize;
      if (_parkedStrips.remove(previous)) {
        _parkedBytes -= previous.byteSize;
      }
      final prevImg = previous.image;
      if (prevImg != null) {
        final prevBytes = previous.byteSize;
        _bytes -= prevBytes;
        _enqueueDisposal(prevImg, prevBytes);
      }
    }

    while (_reserved + _parkedBytes + stripBytes > maxAllowedTotal ||
        _parkedBytes + stripBytes > maxParkedPool) {
      _StripBuffer? victim;
      for (final s in _parkedStrips) {
        final owner = s.owner;
        if (owner == null || owner.users.isEmpty) {
          victim = s;
          break;
        }
      }
      if (victim == null) {
        _bytes -= stripBytes;
        _enqueueDisposal(img, stripBytes);
        return;
      }
      _evictParkedStrip(victim);
    }

    entry.residentStrips[strip.start] = strip;
    entry.parkedBytes += stripBytes;
    _parkedStrips.add(strip);
    _parkedBytes += stripBytes;
  }

  void _recordFrameUpload(int imageBytes) {
    _frameUploadedBytes += imageBytes;
    _frameUploadedImages++;
  }

  void _enqueueDisposal(ui.Image image, int imgBytes) {
    // Never call image.dispose() synchronously here: enqueue may run inside
    // Canvas.paint() (e.g. ping-pong swap or LRU eviction), and disposing a
    // ui.Image mid-frame risks use-after-dispose if an earlier sibling draw in
    // the same frame references it. Always drain after paint finishes.
    _disposalQueue.add(image);
    _deadBytes += imgBytes;
    _scheduleDisposal(urgent: _liveFootprint + _deadBytes > maximumBytes);
  }

  void _compactDisposalQueue() {
    if (_disposalHead >= _disposalQueue.length) {
      _disposalQueue.clear();
      _disposalHead = 0;
      _deadBytes = 0;
    } else if (_disposalHead > 64 &&
        _disposalHead * 2 >= _disposalQueue.length) {
      _disposalQueue.removeRange(0, _disposalHead);
      _disposalHead = 0;
    }
  }

  void _disposeQueuedOne() {
    final image = _disposalQueue[_disposalHead++];
    _deadBytes -= image.width * image.height * 4;
    image.dispose();
  }

  void _drainDisposalBatch(int count, {int maxMicros = 0}) {
    if (count <= 0 || _disposalHead >= _disposalQueue.length) return;
    if (maxMicros > 0) {
      _disposalWatch
        ..reset()
        ..start();
    }
    var drained = 0;
    while (_disposalHead < _disposalQueue.length && drained < count) {
      _disposeQueuedOne();
      drained++;
      if (maxMicros > 0 &&
          drained < count &&
          _disposalWatch.elapsedMicroseconds >= maxMicros) {
        break;
      }
    }
    if (maxMicros > 0) _disposalWatch.stop();
    _compactDisposalQueue();
  }

  void _drainByPressure() {
    const int maxBurstCount = 64;
    const int softDeadBytes = 8 * 1024 * 1024;
    var drained = 0;
    while (_disposalHead < _disposalQueue.length &&
        drained < maxBurstCount &&
        (_liveFootprint + _deadBytes > maximumBytes ||
            _deadBytes >= softDeadBytes)) {
      _disposeQueuedOne();
      drained++;
    }
    _compactDisposalQueue();
  }

  void _drainScheduledDisposals() {
    _idleDisposalTimer?.cancel();
    _idleDisposalTimer = null;
    final remaining = _disposalQueue.length - _disposalHead;
    final uploadedBytes = _frameUploadedBytes;
    final uploadedImages = _frameUploadedImages;
    _frameUploadedBytes = 0;
    _frameUploadedImages = 0;
    if (remaining <= 0) return;

    const int softDeadBytes = 8 * 1024 * 1024;
    if (_liveFootprint + _deadBytes > maximumBytes ||
        _deadBytes >= softDeadBytes) {
      _drainByPressure();
    } else {
      final uploadHeavy =
          uploadedBytes >= 2 * 1024 * 1024 || uploadedImages >= 4;
      if (remaining <= disposalBatchSize && !uploadHeavy) {
        _drainDisposalBatch(remaining);
      } else {
        final batch = uploadHeavy ? 4 : disposalBatchSize;
        _drainDisposalBatch(batch, maxMicros: uploadHeavy ? 250 : 350);
      }
    }
    if (_disposalHead < _disposalQueue.length) {
      _scheduleDisposal(
        urgent:
            _liveFootprint + _deadBytes > maximumBytes ||
            _deadBytes >= softDeadBytes,
        allowIdleWakeup: false,
      );
    }
  }

  void _scheduleIdleDrain() {
    if (_disposed ||
        _idleDisposalTimer != null ||
        _disposalHead >= _disposalQueue.length) {
      return;
    }
    _idleDisposalTimer = Timer(const Duration(milliseconds: 120), () {
      _idleDisposalTimer = null;
      if (_disposed || _disposalHead >= _disposalQueue.length) return;
      _drainDisposalBatch(disposalBatchSize, maxMicros: 350);
      if (_disposalHead < _disposalQueue.length) {
        _scheduleIdleDrain();
      }
    });
  }

  void _scheduleDisposal({bool urgent = false, bool allowIdleWakeup = true}) {
    if (_disposed || _disposalHead >= _disposalQueue.length) {
      return;
    }
    _ensureLifecycleObserver();
    if (!_disposalScheduled) {
      _disposalScheduled = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _disposalScheduled = false;
        if (_disposed) return;
        _drainScheduledDisposals();
      });
    }
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (urgent || (allowIdleWakeup && phase == SchedulerPhase.idle)) {
      _idleDisposalTimer?.cancel();
      _idleDisposalTimer = null;
      SchedulerBinding.instance.ensureVisualUpdate();
    } else if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      _scheduleIdleDrain();
    }
  }

  void _flushAllDisposals() {
    _idleDisposalTimer?.cancel();
    _idleDisposalTimer = null;
    _frameUploadedBytes = 0;
    _frameUploadedImages = 0;
    while (_disposalHead < _disposalQueue.length) {
      _disposalQueue[_disposalHead++].dispose();
    }
    _disposalQueue.clear();
    _disposalHead = 0;
    _deadBytes = 0;
  }

  void _evict(_RasterEntry entry, {bool immediateDispose = false}) {
    _admissionGeneration++;
    _entries.remove(entry.key);
    entry.retired = true;
    _reserved -= entry.weight;
    if (entry.poster) _posterWeight -= entry.weight;
    if (_demotableEntries.remove(entry)) {
      _totalDemotableBytes -= entry.demotableBytes;
    }
    if (entry.users.isEmpty) {
      if (entry.poster) {
        if (_unpinnedPosters.remove(entry)) {
          _unpinnedPosterBytes -= entry.weight;
        }
      } else {
        if (_unpinnedAnims.remove(entry)) {
          _unpinnedAnimBytes -= entry.weight;
          _unpinnedAnimDemotableBytes -= entry.demotableBytes;
        }
      }
    }
    _coordinator.onEntryReleased(entry);
    _coordinator.disposeEntrySurface(
      entry,
      immediate: immediateDispose || _disposed,
    );

    void disposeImage(ui.Image? img) {
      if (img == null) return;
      final imgBytes = img.width * img.height * 4;
      _bytes -= imgBytes;
      if (immediateDispose || _disposed) {
        img.dispose();
      } else {
        _enqueueDisposal(img, imgBytes);
      }
    }

    _clearEntryParkedStrips(entry, immediateDispose: immediateDispose);

    disposeImage(entry.rendering?.image);
    entry.rendering = null;
    disposeImage(entry.background?.image);
    entry.background = null;

    if (entry.users.isNotEmpty) {
      _coordinator.onEntryUnpinned(entry);
      if (entry.users.length == 1) {
        entry.users.first._rasterInvalidated(entry);
      } else {
        for (final player in entry.users.toList(growable: false)) {
          player._rasterInvalidated(entry);
        }
      }
      entry.users.clear();
    }
  }

  /// Evicts all unpinned entries (entries with no active players/widgets) to free GPU textures.
  void evictUnpinned() {
    _admissionGeneration++;
    _evictAllParkedStrips(immediateDispose: true);
    while (_unpinnedAnims.isNotEmpty) {
      _evict(_unpinnedAnims.first, immediateDispose: true);
    }
    while (_unpinnedPosters.isNotEmpty) {
      _evict(_unpinnedPosters.first, immediateDispose: true);
    }
    _flushAllDisposals();
    _HardwareSurfaceBridge.trimPool();
  }

  /// Releases all images, including active entries; players reacquire on draw.
  void clear() {
    _lastError = null;
    _admissionGeneration++;
    _evictAllParkedStrips(immediateDispose: true);
    for (final entry in _entries.values.toList(growable: false)) {
      _evict(entry, immediateDispose: true);
    }
    _flushAllDisposals();
    _HardwareSurfaceBridge.trimPool();
    _coordinator.clear(clearWorkerMemory: true);
    _unpinnedAnims.clear();
    _unpinnedPosters.clear();
    _demotableEntries.clear();
    _parkedStrips.clear();
    _parkedBytes = 0;
    _unpinnedAnimBytes = 0;
    _unpinnedPosterBytes = 0;
    _totalDemotableBytes = 0;
    _unpinnedAnimDemotableBytes = 0;
  }

  /// Releases all retained images and stops this cache's workers.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final observer = _lifecycleObserver;
    if (observer != null) {
      _lifecycleObserver = null;
      if (SchedulerBinding.instance case final WidgetsBinding binding) {
        binding.removeObserver(observer);
      }
    }
    clear();
    _coordinator.dispose();
  }
}

final class _RasterCacheLifecycleObserver with WidgetsBindingObserver {
  _RasterCacheLifecycleObserver(this._cache);

  final FastLottieRasterCache _cache;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cache._disposed) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      // Flush retired textures immediately before the OS stops vsync callbacks.
      _cache._flushAllDisposals();
      if (identical(DefaultRasterCacheScope.current, _cache) &&
          DefaultRasterCacheScope.isIdle) {
        DefaultRasterCacheScope.disposeIdleNow();
      }
    }
  }

  @override
  void didHaveMemoryPressure() {
    if (_cache._disposed) return;
    _cache.evictUnpinned();
    if (identical(DefaultRasterCacheScope.current, _cache) &&
        DefaultRasterCacheScope.isIdle) {
      DefaultRasterCacheScope.disposeIdleNow();
    }
  }
}

final class _StripBuffer {
  const _StripBuffer({
    required this.image,
    required this.start,
    required this.count,
    required this.cropX,
    required this.cropY,
    required this.cropW,
    required this.cropH,
    required this.uniqueCount,
    required this.slotMap,
    this.owner,
  });

  /// Cropped and slot-compacted GPU strip texture, or null for an all-blank strip.
  final ui.Image? image;
  final int start;
  final int count;
  final int cropX;
  final int cropY;
  final int cropW;
  final int cropH;
  final int uniqueCount;
  final Uint8List? slotMap;
  final _RasterEntry? owner;

  bool get isEmpty =>
      image == null || cropW <= 0 || cropH <= 0 || uniqueCount <= 0;

  int get byteSize {
    final img = image;
    return img == null ? 0 : img.width * img.height * 4;
  }

  int slotOffsetY(int slot) {
    final map = slotMap;
    final u = map != null ? map[slot] : slot;
    return uniqueCount <= 1 ? 0 : u * (cropH + 1);
  }
}

class _RasterEntry {
  _RasterEntry(
    this.key,
    this.weight,
    this.minWeight,
    this.poster, {
    required this.totalFrames,
    required this.sourceFrames,
    required this.framesPerStrip,
    required this.frameStep,
    required this.entryKey,
    this.useHardwareSurface = false,
  });

  final (String, Size, bool, int) key;
  int weight;
  final int minWeight;
  final bool poster;
  final int totalFrames;
  final int sourceFrames;
  int framesPerStrip;
  int stripGeneration = 0;
  bool useHardwareSurface;
  int get demotableBytes => (useHardwareSurface || framesPerStrip > 1)
      ? math.max(0, weight - minWeight)
      : 0;
  final double frameStep;
  final String entryKey;
  int? workerShard;

  final users = <FastLottiePlayer>{};
  bool retired = false;
  Object? rasterError;
  bool retriedWorkerFailure = false;
  int lastTouched = 0;

  // Ping-pong double-buffer + bounded resident loop strip state.
  _StripBuffer? rendering;
  int lastRenderingSlot = 0;
  _StripBuffer? background;
  final residentStrips = <int, _StripBuffer>{};
  int parkedBytes = 0;
  int? lastMissFrameStamp;
  FastLottiePlayer? lastMissPlayer;
  int inFlightStripStart = -1;
  int inFlightStripCount = 0;
  int desiredFrameIndex = -1;
  int pendingStripStart = -1;
  int pendingStripCount = 0;
  bool hasPlayedAdvance = false;
  bool queuedForRaster = false;
  bool queuedHighPriority = false;

  // Zero-copy Android HardwareBuffer surface state (used when supported).
  int? textureId;
  int surfaceHandle = 0;
  int surfaceBytes = 0;
  bool surfaceCreating = false;
  bool surfaceFailed = false;
  bool surfaceHasFrame = false;
  bool surfaceInFlight = false;
  bool surfaceInFlightIsPrewarm = false;
  bool surfacePrewarmed = false;
  int lastRequestedSurfaceFrame = -1;
  int pendingSurfaceFrame = -1;
}
