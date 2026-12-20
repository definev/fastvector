import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

void main() {
  test('reserving storage preserves a partially written contour', () {
    final p = PolyPath(initialVertices: 0, initialContours: 0)
      ..beginContour(false)
      ..addVertex(2, 3)
      ..addVertex(3, 4)
      ..endContour()
      ..beginContour(true)
      ..addVertex(5, 6)
      ..ensureContourCapacity(128)
      ..ensureVertexCapacity(4096)
      ..addVertex(7, 8)
      ..addVertex(9, 8)
      ..endContour();
    expect(p.contourStart.take(2), [0, 2]);
    expect(p.contourEnd.take(2), [2, 5]);
    expect(p.contourClosed.take(2), [0, 1]);
    expect(p.vx.take(5), [2, 3, 5, 7, 9]);
  });

  test('cached outlines grow from small paths without losing contours', () {
    final path = DartVectorPath()..addRect(const Rect2D.fromLTWH(0, 0, 8, 8));
    final small = path.flattenCached();
    expect(small.vx.length, 4);
    expect(small.contourStart.length, 1);
    expect(identical(small, path.flattenCached()), isTrue);
    for (var i = 0; i < 37; i++) {
      path
        ..moveTo(i.toDouble(), 0)
        ..cubicTo(125, 250, -110, 98, 10, 11)
        ..close();
    }
    final actual = path.flattenCached(tolerance: .05);
    final expected = path.flatten(tolerance: .05);
    expect(actual.vertexCount, greaterThan(PolyPath.defaultVertices));
    expect(
      actual.vx.take(actual.vertexCount),
      expected.vx.take(expected.vertexCount),
    );
    expect(
      actual.vy.take(actual.vertexCount),
      expected.vy.take(expected.vertexCount),
    );
    expect(
      actual.contourEnd.take(actual.contourCount),
      expected.contourEnd.take(expected.contourCount),
    );
    expect(actual.contourClosed.take(actual.contourCount), everyElement(1));
    expect(small.vertexCount, 4);
  });

  test('flatten returns independent geometry after path edits', () {
    final path = DartVectorPath()..addRect(const Rect2D.fromLTWH(2, 3, 5, 7));
    final first = path.flatten();
    path
      ..reset()
      ..moveTo(9, 8)
      ..lineTo(4, 5);
    final second = path.flatten();
    expect(first.vx.take(first.vertexCount), [2, 7, 7, 2]);
    expect(first.contourClosed.first, 1);
    expect(second.vx.take(second.vertexCount), [9, 4]);
    expect(second.contourClosed.first, 0);
  });

  for (final native in [false, true]) {
    test(
      'solid rectangles match path coverage and preserve padding (native=$native)',
      () {
        final backend = SoftwareVectorBackend(preferNative: native);
        addTearDown(backend.dispose);
        for (final stride in [71, 76]) {
          final a = PixelBufferSurface(71, 19, rowStride: stride);
          final b = PixelBufferSurface(71, 19, rowStride: stride);
          final direct = backend.openCanvas(a),
              reference = backend.openCanvas(b);
          addTearDown(a.dispose);
          addTearDown(b.dispose);
          addTearDown(direct.dispose);
          addTearDown(reference.dispose);
          for (final buf in [a.buffer, b.buffer]) {
            buf.typedList.fillRange(0, stride * 19, 0x807f2412);
          }
          for (final alpha in [255, 127, 1, 254, 0]) {
            final paint = VectorPaint()
              ..color = Color32((alpha << 24) | 0x33ab77);
            for (final w in [71, 1, 3, 4, 7, 8, 16, 17, 66]) {
              final rect = Rect2D.fromLTWH(0, -3, w.toDouble(), 25);
              for (final c in [direct, reference]) {
                c.save();
                if (w != 71) {
                  c
                    ..clipRect(const Rect2D.fromLTWH(5, 3, 63, 13))
                    ..transform(const Affine2D(-1, 0, 0, 1, 68, 0));
                }
              }
              direct
                ..drawRect(rect, paint)
                ..restore();
              reference
                ..drawBezierPath(DartVectorPath()..addRect(rect), paint)
                ..restore();
              expect(
                a.buffer.typedList,
                orderedEquals(b.buffer.typedList),
                reason: 'stride=$stride width=$w alpha=$alpha',
              );
            }
          }
        }
      },
    );

    test(
      'rectangle and path agree across clips and transforms (native=$native)',
      () {
        final backend = SoftwareVectorBackend(preferNative: native);
        addTearDown(backend.dispose);
        final actual = PixelBufferSurface(56, 48, rowStride: 61);
        final expected = PixelBufferSurface(56, 48, rowStride: 61);
        addTearDown(actual.dispose);
        addTearDown(expected.dispose);
        final a = backend.openCanvas(actual), b = backend.openCanvas(expected);
        addTearDown(a.dispose);
        addTearDown(b.dispose);
        const rect = Rect2D.fromLTWH(3.25, 2.75, 19, 24);
        const clip = Rect2D.fromLTWH(4, 1.25, 25, 21);
        final path = DartVectorPath()..addRect(rect);
        for (final m in const [
          Affine2D(1.25, .15, -.22, .82, 4.2, 1.4),
          Affine2D(-1.5, 0, 0, 1, 42, 6),
          Affine2D(0, 1, -1, 0, 41, 3),
        ]) {
          for (final style in VectorStyle.values) {
            final paint = VectorPaint()
              ..style = style
              ..strokeWidth = 2.75
              ..color = const Color32(0xacdd4400);
            a
              ..save()
              ..transform(m)
              ..clipRect(clip);
            b
              ..save()
              ..transform(m)
              ..clipPath(DartVectorPath()..addRect(clip));
            a
              ..drawRect(rect, paint)
              ..restore();
            b
              ..drawBezierPath(path, paint)
              ..restore();
            expect(
              actual.copyBgraBytes(),
              orderedEquals(expected.copyBgraBytes()),
            );
          }
        }
        a.clipRect(const Rect2D.fromLTRB(18, 2, 5, 32));
        a.drawRect(rect, VectorPaint());
        expect(actual.copyBgraBytes(), orderedEquals(expected.copyBgraBytes()));
      },
    );

    test(
      'oversized path followed by an implicit move resets the sink (native=$native)',
      () {
        final backend = SoftwareVectorBackend(preferNative: native);
        final surface = PixelBufferSurface(32, 32);
        final canvas = backend.openCanvas(surface);
        addTearDown(backend.dispose);
        addTearDown(surface.dispose);
        addTearDown(canvas.dispose);
        final path = DartVectorPath();
        for (var i = 0; i <= PolyPath.softMaxContours; i++) {
          path.addRect(Rect2D.fromLTWH(40 + i.toDouble(), 40, 1, 1));
        }
        path.addRect(const Rect2D.fromLTWH(21, 21, 4, 4));
        canvas.drawBezierPath(path, VectorPaint());
        expect(surface.buffer.typedList[22 * 32 + 22], 0xff000000);
        canvas.drawBezierPath(
          DartVectorPath()
            ..moveTo(19, 21)
            ..lineTo(24, 22),
          VectorPaint(),
        );
        path
          ..reset()
          ..lineTo(14, 0)
          ..lineTo(0, 14)
          ..close();
        canvas.drawBezierPath(path, VectorPaint());
        expect(surface.buffer.typedList[2 * 32 + 2], 0xff000000);
        expect(surface.buffer.typedList[10 * 32 + 10], 0);
      },
    );
  }
}
