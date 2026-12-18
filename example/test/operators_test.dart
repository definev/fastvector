import 'dart:convert';

import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie_example/labs/operators.dart';
import 'package:fastlottie_example/labs/presets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Source lab presets survive JSON serialization', () {
    for (final name in [
      'Expression',
      'Time remap',
      'Fill effect',
      'Inner shadow',
    ]) {
      final bytes = utf8.encode(jsonEncode(sourcePreset(name)));
      expect(
        FastLottieComposition.fromBytes(bytes).isStatic,
        isFalse,
        reason: name,
      );
    }
  });
  test('Gradient edits reuse the flower and only target petals', () {
    final flower = bloom();
    final gradients = flower.bindings.where(
      (b) => b.property == LottieProperty.gradient,
    );
    expect(
      gradients.map((b) => b.path.last),
      unorderedEquals(['Sun', 'Petal']),
    );
    final keys = <String>{};
    for (final colors in petals.values) {
      final variant = flower.withStyle(
        FastLottieStyle(
          values: [
            LottieTarget.path(['**', 'Petal']).gradientRgb(colors),
          ],
        ),
      );
      expect(variant.sharesAnimationWith(flower), isTrue);
      expect(keys.add(variant.contentKey), isTrue);
    }
  });
  test('Shape and layer combinations compile as animated documents', () {
    for (final merge in [0, 2, 3, 4, 5]) {
      expect(bloom(merge: merge).isStatic, isFalse);
    }
    for (var blend = 0; blend < blends.length; blend++) {
      for (var matte = 0; matte <= 4; matte++) {
        expect(
          layers(blend: blend, matte: matte, mask: true).isStatic,
          isFalse,
        );
      }
    }
  });
}
