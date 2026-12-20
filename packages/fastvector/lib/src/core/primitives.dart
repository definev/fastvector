import 'dart:math' as math;
import 'dart:typed_data';

final class Rect2D {
  const Rect2D.fromLTRB(this.left, this.top, this.right, this.bottom);
  const Rect2D.fromLTWH(double x, double y, double w, double h)
    : this.fromLTRB(x, y, x + w, y + h);
  static const zero = Rect2D.fromLTRB(0, 0, 0, 0);
  static const largest = Rect2D.fromLTRB(-1e9, -1e9, 1e9, 1e9);
  final double left, top, right, bottom;
  double get width => right - left;
  double get height => bottom - top;
  bool get isEmpty => left >= right || top >= bottom;
  Rect2D shift(Offset2D delta) => Rect2D.fromLTRB(
    left + delta.dx,
    top + delta.dy,
    right + delta.dx,
    bottom + delta.dy,
  );
  Rect2D inflate(double d) =>
      Rect2D.fromLTRB(left - d, top - d, right + d, bottom + d);
  Rect2D intersect(Rect2D other) => Rect2D.fromLTRB(
    math.max(left, other.left),
    math.max(top, other.top),
    math.min(right, other.right),
    math.min(bottom, other.bottom),
  );
  bool overlaps(Rect2D other) =>
      left < other.right &&
      top < other.bottom &&
      right > other.left &&
      bottom > other.top;
}

final class Offset2D {
  const Offset2D(this.dx, this.dy);
  static const zero = Offset2D(0, 0);
  final double dx, dy;
  double get distance => math.sqrt(dx * dx + dy * dy);
  Offset2D operator +(Offset2D other) => Offset2D(dx + other.dx, dy + other.dy);
  Offset2D operator -(Offset2D other) => Offset2D(dx - other.dx, dy - other.dy);
  Offset2D operator *(double factor) => Offset2D(dx * factor, dy * factor);
}

/// An affine transform in column order: x' = ax + cy + tx, y' = bx + dy + ty.
final class Affine2D {
  const Affine2D(this.a, this.b, this.c, this.d, this.tx, this.ty);

  factory Affine2D.fromMatrix4(Float64List m) =>
      Affine2D(m[0], m[1], m[4], m[5], m[12], m[13]);

  static const identity = Affine2D(1, 0, 0, 1, 0, 0);

  final double a, b, c, d, tx, ty;

  Offset2D transformPoint(Offset2D point) => Offset2D(
    a * point.dx + c * point.dy + tx,
    b * point.dx + d * point.dy + ty,
  );

  /// Composes [other] first, then applies this transform.
  Affine2D operator *(Affine2D other) => Affine2D(
    a * other.a + c * other.b,
    b * other.a + d * other.b,
    a * other.c + c * other.d,
    b * other.c + d * other.d,
    a * other.tx + c * other.ty + tx,
    b * other.tx + d * other.ty + ty,
  );

  Affine2D translateAfter(Offset2D offset) =>
      Affine2D(a, b, c, d, tx + offset.dx, ty + offset.dy);

  Affine2D? get inverse {
    if (a == 1 && b == 0 && c == 0 && d == 1 && tx == 0 && ty == 0) {
      return Affine2D.identity;
    }
    final determinant = a * d - b * c;
    if (!determinant.isFinite || determinant == 0) return null;
    return Affine2D(
      d / determinant,
      -b / determinant,
      -c / determinant,
      a / determinant,
      (c * ty - d * tx) / determinant,
      (b * tx - a * ty) / determinant,
    );
  }

  /// Writes the affine terms into a reusable, column-major matrix.
  void writeMatrix4(Float64List matrix) {
    matrix[0] = a;
    matrix[2] = matrix[3] = matrix[6] = matrix[7] = 0;
    matrix[8] = matrix[9] = matrix[11] = matrix[14] = 0;
    matrix[1] = b;
    matrix[4] = c;
    matrix[5] = d;
    matrix[10] = 1;
    matrix[12] = tx;
    matrix[13] = ty;
    matrix[15] = 1;
  }
}
