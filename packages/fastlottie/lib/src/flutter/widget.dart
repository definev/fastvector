import 'dart:async';

import 'package:fastlottie_core/cache.dart' show bytesEqualU8;
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'composition.dart';
import 'player.dart';

part 'source_widget.dart';

/// Playback policy supplied by the owning viewport or screen.
///
/// {@category Choosing a Mode}
enum FastLottiePlayback {
  /// Plays normally according to the widget's controller and playback settings.
  active,

  /// Prepares and displays a poster frame.
  prewarm,

  /// Keeps the layout while suspending painting and releasing the cache lease.
  hidden,
}

/// Controls descendants without polling layout on every animation tick.
///
/// The owner determines visibility (including occlusion). [FastLottiePlayback.prewarm]
/// prepares a poster; [FastLottiePlayback.hidden] keeps layout but stops painting,
/// detaches animation listeners and releases the widget's cache lease. External
/// controllers remain owned by their callers and are never stopped by this scope.
///
/// {@category User Guide}
/// {@category Choosing a Mode}
class FastLottiePlaybackScope extends InheritedWidget {
  /// Supplies a playback policy to descendant [FastLottie] widgets.
  const FastLottiePlaybackScope({
    super.key,
    required this.playback,
    required super.child,
  });

  /// Policy applied to descendants.
  final FastLottiePlayback playback;

  /// Returns the nearest scope policy, defaulting to active playback.
  static FastLottiePlayback of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FastLottiePlaybackScope>()
          ?.playback ??
      FastLottiePlayback.active;

  @override
  bool updateShouldNotify(FastLottiePlaybackScope oldWidget) =>
      playback != oldWidget.playback;
}

enum _InternalClock { none, shared, controller }

Size _resolveCompositionSize(
  double? width,
  double? height,
  FastLottieComposition composition,
) {
  if (width != null && height != null) return Size(width, height);
  if (width != null) {
    final h = width.isFinite && composition.width > 0
        ? width * composition.height / composition.width
        : composition.height;
    return Size(width, h);
  }
  if (height != null) {
    final w = height.isFinite && composition.height > 0
        ? height * composition.width / composition.height
        : composition.width;
    return Size(w, height);
  }
  return Size(composition.width, composition.height);
}

Widget _wrapCanvas(
  Widget child, {
  required String? semanticLabel,
  required bool excludeFromSemantics,
}) {
  if (excludeFromSemantics) {
    return ExcludeSemantics(child: child);
  }
  if (semanticLabel != null) {
    return Semantics(label: semanticLabel, image: true, child: child);
  }
  return child;
}

/// Shared playback and layout configuration for compiled and loading widgets.
abstract class _FastLottieWidget extends StatefulWidget {
  const _FastLottieWidget({
    super.key,
    this.controller,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.repeat = true,
    this.animate = true,
    this.mode = const FastLottieRenderMode.raster(),
    this.repaintBoundary = false,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  });

  /// Optional caller-owned animation supplying progress from zero to one.
  final Animation<double>? controller;

  /// Requested width in logical pixels, subject to parent constraints.
  final double? width;

  /// Requested height in logical pixels, subject to parent constraints.
  final double? height;

  /// How to fit the composition inside the available space.
  final BoxFit fit;

  /// How to align the fitted composition inside the widget.
  final Alignment alignment;

  /// Whether internally driven playback loops.
  final bool repeat;

  /// Whether to start the internal controller automatically.
  final bool animate;

  /// Renderer and cache configuration for this widget.
  ///
  /// Defaults to [FastLottieRenderMode.raster] using the shared off-UI raster
  /// pipeline.
  final FastLottieRenderMode mode;

  /// Isolates canvas repaints inside a [RepaintBoundary] so animation ticks
  /// and parent scrolls do not invalidate each other.
  final bool repaintBoundary;

  /// Optional accessibility label exposed via [Semantics] with `image: true`.
  final String? semanticLabel;

  /// Whether to exclude this animation from the semantics tree.
  final bool excludeFromSemantics;
}

/// Plays a compiled composition. Animation ticks only repaint the canvas.
///
/// {@category User Guide}
/// {@category Choosing a Mode}
class FastLottie extends _FastLottieWidget {
  /// Creates a widget that plays a compiled composition.
  const FastLottie({
    super.key,
    required this.composition,
    super.controller,
    super.width,
    super.height,
    super.fit,
    super.alignment,
    super.repeat,
    super.animate,
    super.mode,
    super.repaintBoundary,
    super.semanticLabel,
    super.excludeFromSemantics,
  });

  /// Compiled animation to play.
  final FastLottieComposition composition;

  /// Loads a declared Flutter asset and plays it with loading/error builders.
  /// Uses the nearest [DefaultAssetBundle] unless a bundle is supplied.
  static const asset = FastLottieAsset.new;

  /// Decodes JSON, gzip/TGS or dotLottie bytes and plays the resulting composition.
  /// Equal bytes and options reuse the existing decoded composition across rebuilds.
  static const bytes = FastLottieBytes.new;

  /// Loads and plays a remote `.tgs`, `.json` or `.lottie` resource with automatic
  /// in-flight request cancellation on disposal or URI change.
  static Widget network(
    Uri uri, {
    Key? key,
    Map<String, String>? headers,
    FastLottieOptions options = const FastLottieOptions(),
    FastLottieStyle style = FastLottieStyle.empty,
    String? sourceCacheDirectory,
    int maximumNetworkBytes = 16 * 1024 * 1024,
    int? maximumSourceCacheBytes,
    FastLottieNetworkByteLoader? loader,
    Animation<double>? controller,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    bool repeat = true,
    bool animate = true,
    FastLottieRenderMode mode = const FastLottieRenderMode.raster(),
    bool repaintBoundary = false,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    WidgetBuilder? placeholderBuilder,
    FastLottieErrorBuilder? errorBuilder,
  }) => FastLottieNetwork(
    key: key,
    uri: uri,
    headers: headers,
    options: options,
    style: style,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumNetworkBytes: maximumNetworkBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
    loader: loader,
    controller: controller,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    repeat: repeat,
    animate: animate,
    mode: mode,
    repaintBoundary: repaintBoundary,
    semanticLabel: semanticLabel,
    excludeFromSemantics: excludeFromSemantics,
    placeholderBuilder: placeholderBuilder,
    errorBuilder: errorBuilder,
  );

  @override
  State<FastLottie> createState() => _FastLottieState();
}

class _FastLottieState extends State<FastLottie>
    with SingleTickerProviderStateMixin {
  FastLottiePlayer? _playerInstance;
  FastLottiePlayer get _player => _playerInstance!;
  AnimationController? _controllerInstance;
  AnimationController get _controller => _controllerInstance ??=
      AnimationController(vsync: this, duration: widget.composition.duration);
  _SharedClockAnimation? _sharedAnimation;
  bool _reducedMotion = false;
  bool _tickerEnabled = true;
  bool _inScrollable = false;
  FastLottiePlayback _playback = FastLottiePlayback.active;
  bool get _canPrewarm =>
      _tickerEnabled &&
      (_playback == FastLottiePlayback.prewarm ||
          (_playback == FastLottiePlayback.active && _inScrollable));
  bool get _isPoster => widget.mode.isPoster;
  bool get _useSharedClock =>
      widget.controller == null &&
      widget.repeat &&
      widget.animate &&
      !_isPoster &&
      !_reducedMotion &&
      !widget.composition.isStatic &&
      _playback == FastLottiePlayback.active &&
      widget.composition.duration.inMicroseconds > 0;
  Animation<double> get _activeAnimation {
    if (widget.controller != null) return widget.controller!;
    if (_useSharedClock) {
      return _sharedAnimation ??= _SharedClockAnimation(
        widget.composition.duration,
        widget.composition.contentKey,
      );
    }
    return _controller;
  }

  Animation<double> get _paintAnimation =>
      _playback == FastLottiePlayback.active && !_isPoster
      ? _activeAnimation
      : const AlwaysStoppedAnimation<double>(0);
  bool _repeating = false;
  bool _deactivated = false;
  _InternalClock _activeInternalClock = _InternalClock.none;
  Animation<double> get animation => _activeAnimation;

  void _syncClockHandoff() {
    if (widget.controller != null ||
        _playback != FastLottiePlayback.active ||
        _isPoster ||
        _reducedMotion ||
        widget.composition.isStatic) {
      return;
    }
    final nextClock = _useSharedClock
        ? _InternalClock.shared
        : _InternalClock.controller;
    if (nextClock == _activeInternalClock) return;
    if (nextClock == _InternalClock.shared) {
      if (_activeInternalClock == _InternalClock.controller &&
          _controllerInstance != null) {
        final shared = _sharedAnimation ??= _SharedClockAnimation(
          widget.composition.duration,
          widget.composition.contentKey,
        );
        shared.setDuration(widget.composition.duration);
        shared.setProgress(_controllerInstance!.value);
      }
    } else if (_activeInternalClock == _InternalClock.shared &&
        _sharedAnimation != null) {
      _controller.duration = widget.composition.duration;
      _controller.value = _sharedAnimation!.value;
    }
    _activeInternalClock = nextClock;
  }

  void _updatePlayer() {
    final effectiveMode = _playback == FastLottiePlayback.prewarm
        ? widget.mode.asPoster()
        : widget.mode;
    final previous = _playerInstance;
    final next = FastLottiePlayer(widget.composition, mode: effectiveMode);
    _playerInstance = next;
    if (previous != null) {
      if (previous.composition != widget.composition) {
        next.inheritVectorScene(previous);
      }
      previous.dispose();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _inScrollable = Scrollable.maybeOf(context) != null;
    final nextPlayback = FastLottiePlaybackScope.of(context);
    if (_playerInstance == null || nextPlayback != _playback) {
      _playback = nextPlayback;
      _updatePlayer();
    }
    _play();
  }

  void _play() {
    if (_deactivated) {
      _sharedAnimation?.setActive(false);
      _controllerInstance?.stop();
      return;
    }
    _syncClockHandoff();
    if (_useSharedClock) {
      _controllerInstance?.stop();
      final shared = _sharedAnimation ??= _SharedClockAnimation(
        widget.composition.duration,
        widget.composition.contentKey,
      );
      shared.setDuration(widget.composition.duration);
      shared.setActive(_tickerEnabled);
      _repeating = true;
      return;
    }
    _sharedAnimation?.setActive(false);
    if (_playback != FastLottiePlayback.active ||
        widget.controller != null ||
        !widget.animate ||
        _isPoster ||
        _reducedMotion ||
        widget.composition.isStatic) {
      _controllerInstance?.stop();
    } else if (widget.repeat) {
      if (!_controller.isAnimating || !_repeating) _controller.repeat();
    } else if (!_controller.isCompleted) {
      if (!_controller.isAnimating || _repeating) _controller.forward();
    }
    _repeating = widget.repeat;
  }

  @override
  void deactivate() {
    _deactivated = true;
    _sharedAnimation?.setActive(false);
    _controllerInstance?.stop();
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _deactivated = false;
    _play();
  }

  @override
  void didUpdateWidget(FastLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.composition != widget.composition ||
        oldWidget.mode != widget.mode) {
      _updatePlayer();
      if (!oldWidget.composition.sharesAnimationWith(widget.composition)) {
        _sharedAnimation?.reset(
          widget.composition.duration,
          phaseKey: widget.composition.contentKey,
        );
        if (_controllerInstance != null) {
          _controllerInstance!.stop();
          _controllerInstance!.duration = widget.composition.duration;
          _controllerInstance!.value = 0;
        }
      }
    }
    _play();
  }

  @override
  void dispose() {
    _playerInstance?.dispose();
    _sharedAnimation?.dispose();
    _controllerInstance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = _resolveCompositionSize(
      widget.width,
      widget.height,
      widget.composition,
    );
    if (_playback == FastLottiePlayback.hidden) {
      return _wrapCanvas(
        SizedBox(width: size.width, height: size.height),
        semanticLabel: widget.semanticLabel,
        excludeFromSemantics: widget.excludeFromSemantics,
      );
    }
    return _wrapCanvas(
      _FastLottieLeaf(
        preferredSize: size,
        player: _player,
        animation: _paintAnimation,
        fit: widget.fit,
        alignment: widget.alignment,
        useFrameRate: widget.mode.effectiveUseFrameRate,
        reducedMotion: widget.controller == null && _reducedMotion,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        repaintBoundary: widget.repaintBoundary,
        prewarmOnLayout: _canPrewarm,
      ),
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}

class _FastLottieLeaf extends LeafRenderObjectWidget {
  const _FastLottieLeaf({
    required this.preferredSize,
    required this.player,
    required this.animation,
    required this.fit,
    required this.alignment,
    required this.useFrameRate,
    required this.reducedMotion,
    required this.devicePixelRatio,
    required this.repaintBoundary,
    this.prewarmOnLayout = false,
  });

  final Size preferredSize;
  final FastLottiePlayer player;
  final Animation<double> animation;
  final BoxFit fit;
  final Alignment alignment;
  final bool useFrameRate;
  final bool reducedMotion;
  final double devicePixelRatio;
  final bool repaintBoundary;
  final bool prewarmOnLayout;

  @override
  _RenderFastLottie createRenderObject(BuildContext context) =>
      _RenderFastLottie(
        preferredSize,
        player,
        animation,
        fit,
        alignment,
        useFrameRate,
        reducedMotion,
        devicePixelRatio,
        repaintBoundary,
        prewarmOnLayout,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFastLottie renderObject,
  ) {
    renderObject.update(
      preferredSize: preferredSize,
      player: player,
      animation: animation,
      fit: fit,
      alignment: alignment,
      useFrameRate: useFrameRate,
      reducedMotion: reducedMotion,
      devicePixelRatio: devicePixelRatio,
      repaintBoundary: repaintBoundary,
      prewarmOnLayout: prewarmOnLayout,
    );
  }
}

/// Direct [RenderBox] painting [FastLottiePlayer] without [CustomPaint],
/// [CustomPainter] per-build allocations, intermediate `ChangeNotifier` hops,
/// `canvas.save/translate/restore`, or extra [RepaintBoundary] wrapper nodes.
///
/// Offscreen subtrees such as `Offstage` or `IndexedStack` never silently
/// allocate textures or compete for workers. Scrollable cache-extent children
/// and explicit [FastLottiePlayback.prewarm] scopes prewarm before first
/// [paint] so newly scrolled-in items hit the raster cache without UI-thread
/// vector fallback.
class _RenderFastLottie extends RenderBox {
  _RenderFastLottie(
    this._preferredSize,
    this._player,
    this._animation,
    this._fit,
    this._alignment,
    this._useFrameRate,
    this._reducedMotion,
    this._devicePixelRatio,
    this._repaintBoundary,
    this._prewarmOnLayout,
  );

  Size _preferredSize;
  FastLottiePlayer _player;
  Animation<double> _animation;
  BoxFit _fit;
  Alignment _alignment;
  bool _useFrameRate;
  bool _reducedMotion;
  double _devicePixelRatio;
  bool _repaintBoundary;
  bool _prewarmOnLayout;

  double? _lastSample;
  bool _listening = false;
  bool _usingHardwareSurface = false;
  bool _lastPrefersHardwareSurface = false;
  FastLottiePlayer? _prewarmedPlayer;
  Size? _prewarmedSize;
  double? _prewarmedDpr;

  bool get _animated => !_player.composition.isStatic && !_reducedMotion;
  double get _sample =>
      _animated ? _player.sampleForRepaint(_animation.value, _useFrameRate) : 0;

  @override
  bool get isRepaintBoundary => _repaintBoundary;

  @override
  bool get alwaysNeedsCompositing => _player.prefersHardwareSurface;

  void update({
    required Size preferredSize,
    required FastLottiePlayer player,
    required Animation<double> animation,
    required BoxFit fit,
    required Alignment alignment,
    required bool useFrameRate,
    required bool reducedMotion,
    required double devicePixelRatio,
    required bool repaintBoundary,
    required bool prewarmOnLayout,
  }) {
    final sizeChanged = _preferredSize != preferredSize;
    final boundaryChanged = _repaintBoundary != repaintBoundary;
    final playerChanged = !identical(_player, player);
    final animationChanged = !identical(_animation, animation);
    final wasAnimated = _animated;
    final nextAnimated = !player.composition.isStatic && !reducedMotion;
    final needsRewire =
        playerChanged || animationChanged || wasAnimated != nextAnimated;
    final prewarmParamsChanged =
        playerChanged ||
        _fit != fit ||
        _alignment != alignment ||
        _devicePixelRatio != devicePixelRatio ||
        _prewarmOnLayout != prewarmOnLayout;
    final paintChanged =
        playerChanged ||
        animationChanged ||
        _fit != fit ||
        _alignment != alignment ||
        _useFrameRate != useFrameRate ||
        _reducedMotion != reducedMotion ||
        _devicePixelRatio != devicePixelRatio;

    if (_listening && needsRewire) {
      if (!_player.isDisposed) {
        _player.removeListener(_onPlayerInvalidate);
      }
      if (wasAnimated) {
        _animation.removeListener(_onAnimationTick);
      }
    }

    _preferredSize = preferredSize;
    _player = player;
    _animation = animation;
    _fit = fit;
    _alignment = alignment;
    _useFrameRate = useFrameRate;
    _reducedMotion = reducedMotion;
    _devicePixelRatio = devicePixelRatio;
    _repaintBoundary = repaintBoundary;
    _prewarmOnLayout = prewarmOnLayout;
    _lastSample = _sample;
    if (prewarmParamsChanged) {
      _prewarmedPlayer = null;
    }

    if (_listening && needsRewire) {
      if (!_player.isDisposed) {
        _player.addListener(_onPlayerInvalidate);
      }
      if (_animated) {
        _animation.addListener(_onAnimationTick);
      }
    }

    final prefersHw = _player.prefersHardwareSurface;
    if (boundaryChanged || prefersHw != _lastPrefersHardwareSurface) {
      _lastPrefersHardwareSurface = prefersHw;
      markNeedsCompositingBitsUpdate();
    }
    if (sizeChanged) {
      markNeedsLayout();
    } else {
      if (prewarmParamsChanged && hasSize) {
        _maybePrewarm();
      }
      if (paintChanged) {
        markNeedsPaint();
      }
    }
  }

  void _attachListeners() {
    if (_listening) return;
    _listening = true;
    if (!_player.isDisposed) {
      _player.addListener(_onPlayerInvalidate);
    }
    if (_animated) {
      _animation.addListener(_onAnimationTick);
    }
    _lastSample = _sample;
  }

  void _detachListeners() {
    if (!_listening) return;
    _listening = false;
    if (!_player.isDisposed) {
      _player.removeListener(_onPlayerInvalidate);
    }
    if (_animated) {
      _animation.removeListener(_onAnimationTick);
    }
  }

  void _onAnimationTick() {
    final sample = _sample;
    if (sample == _lastSample) return;
    _lastSample = sample;
    if (_usingHardwareSurface &&
        _player.advanceHardwareSurface(_animation.value, _useFrameRate)) {
      return;
    }
    markNeedsPaint();
  }

  void _onPlayerInvalidate() {
    _lastSample = _sample;
    final prefersHw = _player.prefersHardwareSurface;
    if (prefersHw != _lastPrefersHardwareSurface) {
      _lastPrefersHardwareSurface = prefersHw;
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lastPrefersHardwareSurface = _player.prefersHardwareSurface;
    _attachListeners();
  }

  @override
  void detach() {
    _detachListeners();
    super.detach();
  }

  @override
  void dispose() {
    _detachListeners();
    super.dispose();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_preferredSize);

  @override
  void performLayout() {
    size = constraints.constrain(_preferredSize);
    _maybePrewarm();
  }

  void _maybePrewarm() {
    if (_prewarmOnLayout &&
        !_player.isDisposed &&
        _player.rasterCache != null &&
        size.isFinite &&
        !size.isEmpty &&
        (_prewarmedSize != size ||
            !identical(_prewarmedPlayer, _player) ||
            _prewarmedDpr != _devicePixelRatio)) {
      _prewarmedPlayer = _player;
      _prewarmedSize = size;
      _prewarmedDpr = _devicePixelRatio;
      _player.prewarm(
        destinationSize: size,
        fit: _fit,
        alignment: _alignment,
        devicePixelRatio: _devicePixelRatio,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty || _player.isDisposed) return;
    final surface = _player.resolveHardwareSurface(
      destinationSize: size,
      progress: _reducedMotion ? 0 : _animation.value,
      fit: _fit,
      alignment: _alignment,
      useFrameRate: _useFrameRate,
      devicePixelRatio: _devicePixelRatio,
    );
    if (surface != null) {
      _usingHardwareSurface = true;
      context.addLayer(
        TextureLayer(
          rect: surface.targetLocal.shift(offset),
          textureId: surface.textureId,
          filterQuality: surface.filterQuality,
        ),
      );
      return;
    }
    _usingHardwareSurface = false;
    if (_player.hasPendingHardwareSurface) {
      return;
    }
    _player.draw(
      context.canvas,
      offset & size,
      _reducedMotion ? 0 : _animation.value,
      fit: _fit,
      alignment: _alignment,
      useFrameRate: _useFrameRate,
      devicePixelRatio: _devicePixelRatio,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Size>('preferredSize', _preferredSize));
    properties.add(EnumProperty<BoxFit>('fit', _fit));
    properties.add(DiagnosticsProperty<Alignment>('alignment', _alignment));
    properties.add(
      FlagProperty(
        'repaintBoundary',
        value: _repaintBoundary,
        ifTrue: 'isRepaintBoundary',
      ),
    );
  }
}

/// Coalesces repeating [FastLottie] widgets onto a single vsync [Ticker]
/// instead of registering one [AnimationController] ticker per widget.
final class _SharedPlaybackClock {
  static final _SharedPlaybackClock instance = _SharedPlaybackClock._();
  _SharedPlaybackClock._();

  final _active = <_SharedClockAnimation>[];
  final _tickSnapshot = <_SharedClockAnimation>[];
  final _phaseAnchors = <String, int>{};
  static const int _maxPhaseAnchors = 256;
  Ticker? _ticker;
  int _lastElapsedUs = 0;
  bool _ticking = false;

  void _rememberPhaseAnchor(String key, int anchorUs) {
    _phaseAnchors.remove(key);
    if (_phaseAnchors.length >= _maxPhaseAnchors) {
      _phaseAnchors.remove(_phaseAnchors.keys.first);
    }
    _phaseAnchors[key] = anchorUs;
  }

  void attach(_SharedClockAnimation animation) {
    if (_active.contains(animation)) return;
    _active.add(animation);
    if (_ticker == null) {
      _lastElapsedUs = 0;
      _phaseAnchors.clear();
      _ticker = Ticker(_onTick, debugLabel: 'fastlottie.sharedClock')..start();
    }
    if (animation._syncToPhase) {
      final key = animation._phaseKey;
      final existing = _phaseAnchors[key];
      if (existing != null) {
        _rememberPhaseAnchor(key, existing);
        animation._anchorUs = existing;
        final elapsed = _lastElapsedUs - existing;
        final mod = elapsed >= 0 ? elapsed % animation._periodUs : 0;
        animation._value = mod / animation._periodUs;
      } else {
        _rememberPhaseAnchor(key, _lastElapsedUs);
        animation._anchorUs = _lastElapsedUs;
      }
    } else {
      animation._anchorUs = _lastElapsedUs - animation._offsetUs;
    }
  }

  void detach(_SharedClockAnimation animation) {
    if (!_active.remove(animation)) return;
    if (_active.isEmpty) {
      _ticker?.stop();
      _ticker?.dispose();
      _ticker = null;
      _lastElapsedUs = 0;
      _phaseAnchors.clear();
    }
  }

  void _onTick(Duration elapsed) {
    final nowUs = elapsed.inMicroseconds;
    _lastElapsedUs = nowUs;
    if (_active.isEmpty) return;
    final List<_SharedClockAnimation> snapshot;
    final useScratch = !_ticking;
    if (useScratch) {
      _ticking = true;
      _tickSnapshot
        ..clear()
        ..addAll(_active);
      snapshot = _tickSnapshot;
    } else {
      snapshot = List.of(_active, growable: false);
    }
    try {
      for (var i = 0; i < snapshot.length; i++) {
        snapshot[i]._advance(nowUs);
      }
    } finally {
      if (useScratch) {
        _tickSnapshot.clear();
        _ticking = false;
      }
    }
  }
}

final class _SharedClockAnimation extends Animation<double>
    with
        AnimationEagerListenerMixin,
        AnimationLocalListenersMixin,
        AnimationLocalStatusListenersMixin {
  _SharedClockAnimation(Duration duration, this._phaseKey)
    : _periodUs = duration.inMicroseconds > 0 ? duration.inMicroseconds : 1;

  int _periodUs;
  String _phaseKey;
  int _offsetUs = 0;
  int _anchorUs = 0;
  double _value = 0.0;
  bool _syncToPhase = true;
  bool _desiredActive = false;
  bool _clockAttached = false;
  int _listenerCount = 0;
  bool _disposed = false;

  @override
  double get value => _value;

  @override
  AnimationStatus get status =>
      _desiredActive ? AnimationStatus.forward : AnimationStatus.dismissed;

  @override
  void didRegisterListener() {
    _listenerCount++;
    _syncClock();
  }

  @override
  void didUnregisterListener() {
    if (_listenerCount > 0) _listenerCount--;
    _syncClock();
  }

  void _syncClock() {
    final shouldRun = !_disposed && _desiredActive && _listenerCount > 0;
    if (shouldRun == _clockAttached) return;
    _clockAttached = shouldRun;
    if (shouldRun) {
      _SharedPlaybackClock.instance.attach(this);
    } else {
      _offsetUs = (_value * _periodUs).round();
      if (_offsetUs != 0) _syncToPhase = false;
      _SharedPlaybackClock.instance.detach(this);
    }
  }

  void setDuration(Duration duration) {
    final next = duration.inMicroseconds > 0 ? duration.inMicroseconds : 1;
    if (next == _periodUs) return;
    _periodUs = next;
    _offsetUs = (_value * _periodUs).round();
    if (_clockAttached) {
      _anchorUs = _SharedPlaybackClock.instance._lastElapsedUs - _offsetUs;
    }
  }

  void setProgress(double value) {
    if (_disposed) return;
    _value = value.clamp(0.0, 1.0);
    _offsetUs = (_value * _periodUs).round();
    _syncToPhase = false;
    if (_clockAttached) {
      _anchorUs = _SharedPlaybackClock.instance._lastElapsedUs - _offsetUs;
    }
  }

  void reset(Duration duration, {String? phaseKey}) {
    _periodUs = duration.inMicroseconds > 0 ? duration.inMicroseconds : 1;
    if (phaseKey != null) _phaseKey = phaseKey;
    _value = 0.0;
    _offsetUs = 0;
    _syncToPhase = true;
    if (_clockAttached) {
      final clock = _SharedPlaybackClock.instance;
      final existing = clock._phaseAnchors[_phaseKey];
      if (existing != null) {
        clock._rememberPhaseAnchor(_phaseKey, existing);
        _anchorUs = existing;
        final elapsed = clock._lastElapsedUs - existing;
        final mod = elapsed >= 0 ? elapsed % _periodUs : 0;
        _value = mod / _periodUs;
      } else {
        clock._rememberPhaseAnchor(_phaseKey, clock._lastElapsedUs);
        _anchorUs = clock._lastElapsedUs;
      }
    }
    notifyListeners();
  }

  void setActive(bool active) {
    if (_disposed || _desiredActive == active) return;
    _desiredActive = active;
    _syncClock();
  }

  void _advance(int nowUs) {
    if (_disposed || !_clockAttached) return;
    final elapsed = nowUs - _anchorUs;
    final mod = elapsed >= 0 ? elapsed % _periodUs : 0;
    final next = mod / _periodUs;
    if (next != _value) {
      _value = next;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _desiredActive = false;
    _listenerCount = 0;
    if (_clockAttached) {
      _clockAttached = false;
      _SharedPlaybackClock.instance.detach(this);
    }
    clearListeners();
    clearStatusListeners();
    super.dispose();
  }
}

/// Paints a caller-owned player, including a prepared raster cache.
/// The caller must dispose [player] and own the animation's lifecycle.
///
/// {@category Choosing a Mode}
class FastLottieView extends StatefulWidget {
  /// Displays an existing player at the supplied progress.
  const FastLottieView({
    super.key,
    required this.player,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.useFrameRate = true,
    this.repaintBoundary = false,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  });

  /// Player owned and disposed by the caller.
  final FastLottiePlayer player;

  /// Caller-owned animation supplying progress from zero to one.
  final Animation<double> progress;

  /// Requested width in logical pixels, subject to parent constraints.
  final double? width;

  /// Requested height in logical pixels, subject to parent constraints.
  final double? height;

  /// How to fit the composition inside the available space.
  final BoxFit fit;

  /// How to align the fitted composition inside the widget.
  final Alignment alignment;

  /// Whether to sample authored frames; false allows vector subframes.
  final bool useFrameRate;

  /// Isolates canvas repaints inside a [RepaintBoundary] so animation ticks
  /// and parent scrolls do not invalidate each other.
  final bool repaintBoundary;

  /// Optional accessibility label exposed via [Semantics] with `image: true`.
  final String? semanticLabel;

  /// Whether to exclude this animation from the semantics tree.
  final bool excludeFromSemantics;

  @override
  State<FastLottieView> createState() => _FastLottieViewState();
}

class _FastLottieViewState extends State<FastLottieView> {
  @override
  Widget build(BuildContext context) {
    final size = _resolveCompositionSize(
      widget.width,
      widget.height,
      widget.player.composition,
    );
    return _wrapCanvas(
      _FastLottieLeaf(
        preferredSize: size,
        player: widget.player,
        animation: widget.progress,
        fit: widget.fit,
        alignment: widget.alignment,
        useFrameRate: widget.useFrameRate,
        reducedMotion: false,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        repaintBoundary: widget.repaintBoundary,
      ),
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}
