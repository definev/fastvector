import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@internal
typedef FastSvgAnimationBounds = ({
  Duration? duration,
  bool infinite,
  bool forwards,
  bool repeat,
});

/// Imperative, zero-reparse runtime controller for [FastSvg].
///
/// Mutating tokens, `#id`/`.class` overrides, palettes, or stroke scale
/// increments [revision] and triggers a direct repaint on attached [FastSvg]
/// painters without reparsing XML, rebuilding widgets, or regenerating cached
/// `ui.Path` geometry.
class FastSvgController extends ChangeNotifier {
  FastSvgController({
    Color? currentColor,
    Color? tint,
    Map<String, Color>? tokens,
    Map<String, FastSvgNodeOverride>? idOverrides,
    Map<String, FastSvgNodeOverride>? classOverrides,
    FastSvgPalette? palette,
    double strokeWidthScale = 1.0,
  }) : _currentColor = currentColor == null
           ? null
           : Color32(currentColor.toARGB32()),
       _tint = tint == null ? null : Color32(tint.toARGB32()),
       _tokens = tokens == null
           ? <String, Color32>{}
           : {
               for (final e in tokens.entries)
                 _normalizeToken(e.key): Color32(e.value.toARGB32()),
             },
       _idOverrides = idOverrides == null
           ? <String, FastSvgNodeOverride>{}
           : Map<String, FastSvgNodeOverride>.of(idOverrides),
       _classOverrides = classOverrides == null
           ? <String, FastSvgNodeOverride>{}
           : Map<String, FastSvgNodeOverride>.of(classOverrides),
       // ignore: prefer_initializing_formals
       _palette = palette,
       // ignore: prefer_initializing_formals
       _strokeWidthScale = strokeWidthScale;

  Color32? _currentColor;
  Color32? _tint;
  final Map<String, Color32> _tokens;
  final Map<String, FastSvgNodeOverride> _idOverrides;
  final Map<String, FastSvgNodeOverride> _classOverrides;
  FastSvgPalette? _palette;
  double _strokeWidthScale;

  bool _isPlaying = false;
  bool _triggerActive = false;
  bool _repeat = false;
  double _playbackSpeed = 1.0;
  Duration? _animationTime;
  int _playEpoch = 0;
  Duration? _lastAnimationFrame;
  int _completionEpoch = 0;
  final Map<Object, FastSvgAnimationBounds? Function()> _animationClients = {};

  int _revision = 0;
  int _batchDepth = 0;
  bool _batchDirty = false;

  /// Monotonic counter incremented on every state mutation.
  int get revision => _revision;

  /// Whether CSS `@keyframes` playback is currently running.
  bool get isPlaying => _isPlaying;

  /// Whether external host trigger selectors (such as `[data-gesture="play"]`)
  /// are currently active.
  bool get isTriggerActive => _triggerActive;

  /// Current CSS animation playback position, or `null` when idle at rest.
  Duration? get animationTime => _animationTime;

  /// Playback speed multiplier (`1.0` = real-time).
  double get playbackSpeed => _playbackSpeed;

  /// Whether finite animations loop automatically when driven by [play].
  bool get repeat => _repeat;

  /// Monotonic counter incremented on each [play] / [stop] / [reset] call.
  int get playEpoch => _playEpoch;

  /// Completion generation used by attached render objects.
  @internal
  int get completionEpoch => _completionEpoch;

  Color? get currentColor =>
      _currentColor == null ? null : Color(_currentColor!.argb);
  Color? get tint => _tint == null ? null : Color(_tint!.argb);
  FastSvgPalette? get palette => _palette;
  double get strokeWidthScale => _strokeWidthScale;

  Map<String, Color32> get tokens => Map.unmodifiable(_tokens);
  Map<String, FastSvgNodeOverride> get idOverrides =>
      Map.unmodifiable(_idOverrides);
  Map<String, FastSvgNodeOverride> get classOverrides =>
      Map.unmodifiable(_classOverrides);

  static String _normalizeToken(String name) =>
      name.startsWith('--') ? name : '--$name';

  void _bump() {
    _revision++;
    if (_batchDepth > 0) {
      _batchDirty = true;
    } else {
      notifyListeners();
    }
  }

  /// Coalesces multiple controller updates into a single repaint notification.
  void batch(void Function() updates) {
    _batchDepth++;
    try {
      updates();
    } finally {
      _batchDepth--;
      if (_batchDepth == 0 && _batchDirty) {
        _batchDirty = false;
        notifyListeners();
      }
    }
  }

  void setCurrentColor(Color? color) {
    final next = color == null ? null : Color32(color.toARGB32());
    if (_currentColor == next) return;
    _currentColor = next;
    _bump();
  }

  void setTint(Color? color) {
    final next = color == null ? null : Color32(color.toARGB32());
    if (_tint == next) return;
    _tint = next;
    _bump();
  }

  /// Sets a CSS custom property token override (accepts `'--primary'` or
  /// `'primary'`).
  void setToken(String name, Color color) {
    final key = _normalizeToken(name);
    final next = Color32(color.toARGB32());
    if (_tokens[key] == next) return;
    _tokens[key] = next;
    _bump();
  }

  void setTokens(Map<String, Color> values) {
    batch(() {
      for (final entry in values.entries) {
        setToken(entry.key, entry.value);
      }
    });
  }

  void removeToken(String name) {
    if (_tokens.remove(_normalizeToken(name)) != null) {
      _bump();
    }
  }

  void setIdOverride(String id, FastSvgNodeOverride override) {
    if (_idOverrides[id] == override) return;
    _idOverrides[id] = override;
    _bump();
  }

  void removeIdOverride(String id) {
    if (_idOverrides.remove(id) != null) {
      _bump();
    }
  }

  void setClassOverride(String className, FastSvgNodeOverride override) {
    if (_classOverrides[className] == override) return;
    _classOverrides[className] = override;
    _bump();
  }

  void removeClassOverride(String className) {
    if (_classOverrides.remove(className) != null) {
      _bump();
    }
  }

  void setPalette(FastSvgPalette? palette) {
    if (_palette == palette) return;
    _palette = palette;
    _bump();
  }

  void setStrokeWidthScale(double scale) {
    if (_strokeWidthScale == scale) return;
    _strokeWidthScale = scale;
    _bump();
  }

  /// Starts or resumes CSS `@keyframes` animation playback.
  ///
  /// By default, restarts from [Duration.zero] and activates external host
  /// trigger selectors (such as `[data-gesture="play"]`), making one-shot
  /// tap-triggered icons work with a single `controller.play()` call.
  void play({
    bool fromStart = true,
    bool activateTriggers = true,
    bool? repeat,
  }) {
    _isPlaying = true;
    _triggerActive = activateTriggers;
    if (repeat != null) _repeat = repeat;
    if (fromStart || _animationTime == null) {
      _animationTime = Duration.zero;
    }
    _playEpoch++;
    _lastAnimationFrame = null;
    _bump();
  }

  /// Pauses CSS `@keyframes` playback at the current [animationTime].
  void pause() {
    if (!_isPlaying) return;
    _isPlaying = false;
    _bump();
  }

  /// Stops CSS `@keyframes` playback and returns the SVG to its static rest
  /// state (`animationTime == null`).
  void stop() {
    if (!_isPlaying && !_triggerActive && _animationTime == null) return;
    _isPlaying = false;
    _triggerActive = false;
    _animationTime = null;
    _playEpoch++;
    _lastAnimationFrame = null;
    _bump();
  }

  /// Alias for [stop] returning the animation to its static rest state.
  void reset() => stop();

  /// Seeks to an exact CSS animation timestamp and pauses playback.
  void seek(Duration time, {bool activateTriggers = true}) {
    final clamped = time.isNegative ? Duration.zero : time;
    _isPlaying = false;
    _triggerActive = activateTriggers;
    _animationTime = clamped;
    _playEpoch++;
    _lastAnimationFrame = null;
    _bump();
  }

  /// Sets the CSS animation playback speed multiplier (must be > 0).
  void setPlaybackSpeed(double speed) {
    if (speed <= 0 || !speed.isFinite) {
      throw ArgumentError.value(speed, 'speed', 'Must be finite and positive');
    }
    if (_playbackSpeed == speed) return;
    _playbackSpeed = speed;
    _bump();
  }

  /// Internal ticker advance invoked by attached [FastSvg] render objects.
  /// Only one render object may advance the shared controller per frame.
  @internal
  bool claimAnimationFrame(Duration timestamp) {
    if (_lastAnimationFrame == timestamp) return false;
    _lastAnimationFrame = timestamp;
    return true;
  }

  /// Registers the timeline requirements of an attached render object.
  @internal
  void registerAnimationClient(
    Object client,
    FastSvgAnimationBounds? Function() bounds,
  ) {
    _animationClients[client] = bounds;
  }

  /// Removes an attached render object's timeline requirements.
  @internal
  void unregisterAnimationClient(Object client) {
    _animationClients.remove(client);
  }

  /// Combines active timelines so the shortest widget cannot stop the others.
  @internal
  FastSvgAnimationBounds? get animationBounds {
    Duration? duration;
    var infinite = false;
    var forwards = false;
    var repeat = _repeat;
    var any = false;
    for (final getBounds in _animationClients.values) {
      final bounds = getBounds();
      if (bounds == null) continue;
      any = true;
      infinite |= bounds.infinite;
      forwards |= bounds.forwards;
      repeat |= bounds.repeat;
      final end = bounds.duration;
      if (end != null && (duration == null || end > duration)) duration = end;
    }
    return any
        ? (
            duration: duration,
            infinite: infinite,
            forwards: forwards,
            repeat: repeat,
          )
        : null;
  }

  /// Publishes a ticker advance to every attached render object.
  @internal
  void advanceAnimationFrame(Duration? nextTime, {required bool stillPlaying}) {
    _animationTime = nextTime;
    if (!stillPlaying) {
      _isPlaying = false;
      if (nextTime == null) _triggerActive = false;
      _completionEpoch++;
    }
    _bump();
  }

  void clear() {
    if (_currentColor == null &&
        _tint == null &&
        _tokens.isEmpty &&
        _idOverrides.isEmpty &&
        _classOverrides.isEmpty &&
        _palette == null &&
        _strokeWidthScale == 1.0) {
      return;
    }
    _currentColor = null;
    _tint = null;
    _tokens.clear();
    _idOverrides.clear();
    _classOverrides.clear();
    _palette = null;
    _strokeWidthScale = 1.0;
    _bump();
  }

  /// Builds a [FastSvgDrawContext] combining controller state with optional
  /// widget-level fallbacks.
  FastSvgDrawContext toDrawContext({
    Color32? fallbackCurrentColor,
    Color32? fallbackTint,
    Map<String, Color32>? fallbackTokens,
    FastSvgPalette? fallbackPalette,
    double fallbackStrokeWidthScale = 1.0,
    Map<int, VectorImage> resolvedImages = const {},
    Duration? fallbackAnimationTime,
    bool fallbackTriggerActive = false,
    bool reducedMotion = false,
  }) {
    final effectiveTokens = fallbackTokens == null || fallbackTokens.isEmpty
        ? _tokens
        : (_tokens.isEmpty
              ? fallbackTokens
              : <String, Color32>{...fallbackTokens, ..._tokens});
    return FastSvgDrawContext(
      currentColor: _currentColor ?? fallbackCurrentColor,
      tint: _tint ?? fallbackTint,
      tokens: effectiveTokens,
      idOverrides: _idOverrides,
      classOverrides: _classOverrides,
      palette: _palette ?? fallbackPalette,
      strokeWidthScale: _strokeWidthScale != 1.0
          ? _strokeWidthScale
          : fallbackStrokeWidthScale,
      resolvedImages: resolvedImages,
      animationTime: _animationTime ?? fallbackAnimationTime,
      triggerActive: _triggerActive || fallbackTriggerActive,
      reducedMotion: reducedMotion,
    );
  }
}
