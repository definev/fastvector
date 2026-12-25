part of '../renderer/raster_core.dart';

/// Marks transitions between consecutive source samples. An unmarked index
/// can share the previous sample only after every visible dependency agrees.
/// The marks become the final table in place. Stop once every transition in
/// the current range is known to change.
final class _FrameChanges {
  _FrameChanges(this.start, int count) : marks = Uint16List(count);

  final double start;
  final Uint16List marks;
  int _firstUnknown = 1;

  Uint16List finish() {
    var current = 0;
    for (var i = 1; i < marks.length; i++) {
      if (marks[i] != 0) current = i;
      marks[i] = current;
    }
    return marks;
  }

  void _mark(int lo, int hi) {
    if (lo < _firstUnknown) lo = _firstUnknown;
    if (lo >= hi) return;
    if (lo + 1 == hi) {
      marks[lo] = 1;
    } else {
      marks.fillRange(lo, hi, 1);
    }
    if (lo == _firstUnknown) {
      while (hi < marks.length && marks[hi] != 0) {
        hi++;
      }
      _firstUnknown = hi;
    }
  }

  // Leave ample headroom for composing offsets, including on JS doubles.
  static bool _exactOffset(double value) =>
      value.abs() < 0x100000000 && value == value.truncateToDouble();

  void collect(_Compiler comp, int offset, int direction, int lo, int hi) {
    if (_firstUnknown >= hi) return;
    final clock = _SampleClock(this, offset, direction);
    for (final layer in comp.layers) {
      if (_firstUnknown >= hi) return;
      // Parenting follows the spatial chain even outside the parent's own
      // visibility interval. Null and hidden layers may still move children.
      if (layer.hasChildren) {
        clock.transform(layer.transform, lo, hi, spatialOnly: true);
      }
      if (layer.hidden || !layer.hasContent) {
        continue;
      }

      // For reverse playback, [ip, op) becomes (offset - op, offset - ip].
      final a = clock.crossing(direction > 0 ? layer.ip : layer.op);
      final b = clock.crossing(direction > 0 ? layer.op : layer.ip);
      final first = math.max(lo, a);
      final end = math.min(hi, b);
      if (first >= end) continue;
      if (first > lo) _mark(first, first + 1);
      if (end < hi) _mark(end, end + 1);
      if (_firstUnknown >= end) continue;
      if (layer.hasChildren) {
        clock.track(layer.transform.opacity, first, end);
      } else {
        clock.transform(layer.transform, first, end);
      }
      if (_firstUnknown >= end) continue;
      final masks = layer.masks;
      if (masks != null) {
        for (final mask in masks) {
          if (mask.mode == 'n') continue;
          clock.source(mask.geometry, first, end);
          clock.track(mask.opacity, first, end);
          clock.track(mask.expand, first, end);
        }
      }
      final fill = layer.fillEffect;
      if (fill != null) {
        clock.track(fill.color, first, end);
        clock.track(fill.opacity, first, end);
      }
      final blur = layer.blurEffect;
      if (blur != null) {
        clock.track(blur.blurriness, first, end);
      }
      final ds = layer.dropShadow;
      if (ds != null) {
        clock.track(ds.color, first, end);
        clock.track(ds.opacity, first, end);
        clock.track(ds.angle, first, end);
        clock.track(ds.distance, first, end);
        clock.track(ds.softness, first, end);
      }
      final group = layer.group;
      if (group != null) {
        // A new layer may expose the same sources over a different interval.
        clock._visitedTrims = null;
        clock.group(group, first, end);
      }
      final child = layer.child;
      if (child == null || _firstUnknown >= end) continue;
      if (layer.timeRemap != null) {
        clock.track(layer.timeRemap, first, end);
      } else if (layer.stretch.abs() == 1 &&
          _exactOffset(layer.offset) &&
          _exactOffset(start) &&
          offset.abs() < 0x100000000) {
        collect(
          child,
          offset + direction * layer.offset.toInt(),
          direction * layer.stretch.toInt(),
          first,
          end,
        );
      } else {
        // Inlined transforms multiply by an inverse stretch, whereas the
        // recursive renderer divides. Rounding can straddle a key boundary.
        _mark(first, end);
      }
    }
  }
}

/// Root sample i maps to (start + i - offset) * direction. Child clocks
/// are composed only for exactly representable integer translations and ±1.
final class _SampleClock {
  _SampleClock(this.changes, this.offset, this.direction);
  final _FrameChanges changes;
  final int offset, direction;
  Set<_Trim>? _visitedTrims;

  // First sample at or beyond a threshold (strictly below when reversed).
  int crossing(double time) {
    final start = changes.start;
    final n = changes.marks.length;
    final estimate = direction > 0
        ? time + offset - start
        : offset - time - start;
    final bounded = estimate.clamp(-1.0, n.toDouble());
    var i = direction > 0
        ? math.max(0, bounded.ceil())
        : math.min(n, bounded.floor() + 1);
    // Compare in the renderer's evaluation order for fractional start times.
    while (i > 0 && _past(i - 1, time)) {
      i--;
    }
    while (i < n && !_past(i, time)) {
      i++;
    }
    return i;
  }

  bool _past(int i, double time) => direction > 0
      ? changes.start + i - offset >= time
      : offset - (changes.start + i) < time;

  void track(Track? track, int lo, int hi) {
    final keys = track?.keyframes;
    if (keys == null || changes._firstUnknown >= hi) return;
    // Both compilers already fold equal endpoints into holds when safe.
    // Include both crossings for interpolations (including spatial curves
    // and changes of contour closure). A hold changes only at its end.
    var a = crossing(keys.firstTime);
    for (var i = 0; i < keys.count - 1; i++) {
      final b = crossing(keys.timeAt(i + 1));
      if (keys.isHold(i)) {
        if (b >= lo && b < hi) changes._mark(b, b + 1);
      } else {
        changes._mark(
          math.max(lo, math.min(a, b)),
          math.min(hi, math.max(a, b) + 1),
        );
      }
      if (changes._firstUnknown >= hi) return;
      a = b;
    }
  }

  void transform(_Transform t, int lo, int hi, {bool spatialOnly = false}) {
    if (t.isStatic) return;
    if (!spatialOnly) track(t.opacity, lo, hi);
    if (t.isSpatialStatic) return;
    track(t.position, lo, hi);
    track(t.x, lo, hi);
    track(t.y, lo, hi);
    track(t.scale, lo, hi);
    track(t.rotation, lo, hi);
    track(t.anchor, lo, hi);
    track(t.skew, lo, hi);
    track(t.skewAxis, lo, hi);
  }

  void group(_Group g, int lo, int hi) {
    if (changes._firstUnknown >= hi || g.isStatic) return;
    transform(g.transform, lo, hi);
    for (var i = 0; i < g.drawCount; i++) {
      if (changes._firstUnknown >= hi) return;
      final d = g.drawAt(i);
      if (d is _Group) {
        group(d, lo, hi);
      } else if (d is _RepeaterDraw) {
        if (d.isStatic) continue;
        track(d.copies, lo, hi);
        track(d.offset, lo, hi);
        track(d.startOpacity, lo, hi);
        track(d.endOpacity, lo, hi);
        transform(d.step, lo, hi);
        group(d.content, lo, hi);
      } else if (d.isStatic) {
        continue;
      } else if (d is _Style) {
        track(d.color, lo, hi);
        track(d.opacity, lo, hi);
        track(d.width, lo, hi);
        final grad = d.gradient;
        if (grad != null) {
          track(grad.stops, lo, hi);
          track(grad.start, lo, hi);
          track(grad.end, lo, hi);
          track(grad.highlightLength, lo, hi);
          track(grad.highlightAngle, lo, hi);
        }
        final dash = d.dash;
        if (dash != null) {
          track(dash.offset, lo, hi);
          for (final interval in dash.intervals) {
            track(interval, lo, hi);
          }
        }
        for (var j = 0; j < d.sourceCount; j++) {
          source(d.sourceAt(j), lo, hi);
        }
      } else {
        changes._mark(lo, hi);
      }
    }
  }

  void source(_PathSource s, int lo, int hi) {
    if (changes._firstUnknown >= hi || s.isPathStatic) return;
    switch (s) {
      case _Shape():
        source(s.content, lo, hi);
      case _Group():
        transform(s.transform, lo, hi, spatialOnly: true);
        for (var i = 0; i < s.sourceCount; i++) {
          source(s.sourceAt(i), lo, hi);
        }
      case _MergePathSource():
        for (final input in s.sources) {
          source(input, lo, hi);
        }
      case _TrimPart():
        final trim = s.trim;
        // All parts depend on the same tracks and inputs. Walking the inputs
        // once per part multiplies the work at every nested trim.
        if (!(_visitedTrims ??= Set<_Trim>.identity()).add(trim)) return;
        track(trim.start, lo, hi);
        track(trim.end, lo, hi);
        track(trim.offset, lo, hi);
        for (final input in trim.inputs) {
          source(input, lo, hi);
        }
      case _OffsetPathGeometry():
        track(s.amount, lo, hi);
        track(s.miterLimit, lo, hi);
        source(s.input, lo, hi);
      case _RoundedGeometry():
        track(s.radius, lo, hi);
        source(s.input, lo, hi);
      case _BezierGeometry():
        track(s.track, lo, hi);
      case _Primitive():
        track(s.position, lo, hi);
        track(s.size, lo, hi);
        track(s.radius, lo, hi);
      case _PolyStarGeometry():
        track(s.points, lo, hi);
        track(s.position, lo, hi);
        track(s.rotation, lo, hi);
        track(s.outerRadius, lo, hi);
        track(s.outerRoundness, lo, hi);
        track(s.innerRadius, lo, hi);
        track(s.innerRoundness, lo, hi);
      default:
        changes._mark(lo, hi);
    }
  }
}
