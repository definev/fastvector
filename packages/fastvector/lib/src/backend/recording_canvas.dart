import '../core/image.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import '../geometry/raster_geometry.dart';
import '../geometry/vector_path.dart';
import 'vector_canvas.dart';

/// Records a display list. Use [VectorCommandRecorder.portable] to replay
/// across backends, or record with a backend's paths to retain its path metrics.
final class VectorCommandRecorder
    with VectorCanvasEffects
    implements VectorCanvas {
  VectorCommandRecorder(this.paths, {required this.capabilities});

  VectorCommandRecorder.portable()
    : paths = const DartVectorPathFactory(),
      capabilities = const VectorBackendCapabilities(
        supportsBlendModes: true,
        supportsImages: true,
      );

  @override
  final VectorPathFactory paths;

  @override
  final VectorBackendCapabilities capabilities;

  final _commands = <void Function(VectorCanvas)>[];
  int _saveDepth = 0;

  /// Replays a balanced display list in order, with the target's current
  /// transform and clip as the starting state. Wrap any top-level transform
  /// and clip changes in save/restore to keep them local to the list.
  void replay(VectorCanvas target) {
    if (paths is! DartVectorPathFactory && !identical(paths, target.paths)) {
      throw ArgumentError.value(target, 'target', 'Incompatible path factory');
    }
    if (identical(this, target)) {
      throw ArgumentError.value(target, 'target', 'Cannot replay into itself');
    }
    if (_saveDepth != 0) {
      throw StateError('Balance save and restore before replaying commands');
    }
    for (final command in _commands) {
      command(target);
    }
  }

  void clear() {
    _commands.clear();
    _saveDepth = 0;
  }

  @override
  void dispose() => clear();

  VectorPath _snapshot(VectorPath path) => paths.create()
    ..fillType = path.fillType
    ..addPath(path, Offset2D.zero);

  VectorPath _replayPath(VectorCanvas target, VectorPath path) {
    if (identical(paths, target.paths)) return path;
    final result = target.paths.create()..fillType = path.fillType;
    (path as DartVectorPath).appendTo(result);
    return result;
  }

  @override
  void save() {
    _saveDepth++;
    _commands.add((target) => target.save());
  }

  @override
  void restore() {
    if (_saveDepth == 0) return;
    _saveDepth--;
    _commands.add((target) => target.restore());
  }

  @override
  void clipRect(Rect2D rect) =>
      _commands.add((target) => target.clipRect(rect));

  @override
  void clipPath(VectorPath path) {
    final copy = _snapshot(path);
    _commands.add((target) => target.clipPath(_replayPath(target, copy)));
  }

  @override
  void saveLayer(Rect2D? bounds, VectorPaint paint) {
    final copy = paint.copy();
    _saveDepth++;
    _commands.add((target) => target.saveLayer(bounds, copy));
  }

  @override
  void translate(double dx, double dy) =>
      _commands.add((target) => target.translate(dx, dy));

  @override
  void transform(Affine2D transform) =>
      _commands.add((target) => target.transform(transform));

  @override
  void drawRect(Rect2D rect, VectorPaint paint) {
    final copy = paint.copy();
    _commands.add((target) => target.drawRect(rect, copy));
  }

  @override
  void drawRoundedRect(
    Rect2D rect,
    double radius,
    VectorPaint paint, {
    double? radiusY,
  }) {
    final copy = paint.copy();
    _commands.add(
      (target) => target.drawRoundedRect(rect, radius, copy, radiusY: radiusY),
    );
  }

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) {
    final geometry = _snapshot(path);
    final copy = paint.copy();
    _commands.add(
      (target) => target.drawBezierPath(_replayPath(target, geometry), copy),
    );
  }

  @override
  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) {
    final geometry = path.cloneImmutable();
    final copy = paint.copy();
    _commands.add(
      (target) => target.drawPolyPath(geometry, copy, fillRule: fillRule),
    );
  }

  @override
  void drawCircle(Offset2D center, double radius, VectorPaint paint) {
    final copy = paint.copy();
    _commands.add((target) => target.drawCircle(center, radius, copy));
  }

  @override
  void drawImageRect(
    VectorImage image,
    Rect2D src,
    Rect2D dst,
    VectorPaint paint,
  ) {
    final copy = paint.copy();
    _commands.add((target) => target.drawImageRect(image, src, dst, copy));
  }

  @override
  void saveBlurLayer(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY, {
    VectorColorFilter? colorFilter,
  }) {
    _saveDepth++;
    _commands.add(
      (target) => target.saveBlurLayer(
        bounds,
        sigmaX,
        sigmaY,
        colorFilter: colorFilter,
      ),
    );
  }
}
