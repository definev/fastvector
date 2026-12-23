import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Opt-in Android 12+ CPU scheduling hint for an actively animating subtree.
///
/// Wrap the entire morph group once. Set [enabled] to false when idle.
/// Only synchronous paint work under this widget is measured. Descendant
/// repaint boundaries paint independently and are not included. Concurrent
/// groups share one session and the smallest requested paint budget.
/// Unsupported platforms and unavailable sessions render normally.
class FastSvgMorphPerformanceHint extends StatelessWidget {
  const FastSvgMorphPerformanceHint({
    super.key,
    required this.child,
    this.enabled = true,
    this.target = const Duration(microseconds: 3200),
  });

  final Widget child;
  final bool enabled;
  final Duration target;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return child;
    return _HintBoundary(
      target: enabled && target > Duration.zero ? target : null,
      child: child,
    );
  }
}

class _HintBoundary extends SingleChildRenderObjectWidget {
  const _HintBoundary({required this.target, required super.child});
  final Duration? target;

  @override
  _HintRenderBox createRenderObject(BuildContext context) =>
      _HintRenderBox(target);

  @override
  void updateRenderObject(BuildContext context, _HintRenderBox renderObject) {
    renderObject.target = target;
  }
}

final _session = _HintSession();

class _HintRenderBox extends RenderProxyBox {
  _HintRenderBox(this._target);
  Duration? _target;

  set target(Duration? value) {
    if (value == _target) return;
    _target = value;
    if (attached) _session.update(this, value);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _session.update(this, _target);
  }

  @override
  void detach() {
    _session.update(this, null);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_target == null || !_session.active || _session.watch.isRunning) {
      super.paint(context, offset);
      return;
    }
    _session.watch.start();
    try {
      super.paint(context, offset);
    } finally {
      _session.watch.stop();
      _session.scheduleReport();
    }
  }
}

class _HintSession with WidgetsBindingObserver {
  static const _channel = MethodChannel('dev.fastvector.fastsvg/hints');
  final _groups = <_HintRenderBox, Duration>{};
  final watch = Stopwatch();
  Duration? _target;
  bool active = false;
  bool _scheduled = false;
  int _generation = 0;

  void update(_HintRenderBox box, Duration? target) {
    final binding = WidgetsBinding.instance;
    if (target == null) {
      if (_groups.remove(box) == null) return;
      if (_groups.isEmpty) binding.removeObserver(this);
    } else {
      if (_groups.isEmpty) binding.addObserver(this);
      _groups[box] = target;
    }
    didChangeAppLifecycleState(
      binding.lifecycleState ?? AppLifecycleState.resumed,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final target = state == AppLifecycleState.resumed && _groups.isNotEmpty
        ? _groups.values.reduce((a, b) => a < b ? a : b)
        : null;
    if (_target == target) return;
    _target = target;
    active = false;
    watch.reset();
    final generation = ++_generation;
    unawaited(
      _send(
        target == null ? 'stop' : 'start',
        target?.inMicroseconds,
        generation,
      ),
    );
  }

  Future<void> _send(String method, int? micros, int generation) async {
    var ok = false;
    try {
      ok =
          await _channel.invokeMethod<bool>(
            method,
            micros == null ? null : micros * 1000,
          ) ??
          false;
    } on MissingPluginException {
      // The host may not register native plugins.
    } on PlatformException {
      // Hints are best effort and must never interrupt animation.
    }
    if (generation == _generation && (method != 'paint' || !ok)) {
      active = ok && method != 'stop';
    }
  }

  void scheduleReport() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final elapsed = watch.elapsedMicroseconds;
      watch.reset();
      if (active && elapsed > 0) {
        unawaited(_send('paint', elapsed, _generation));
      }
    });
  }
}
