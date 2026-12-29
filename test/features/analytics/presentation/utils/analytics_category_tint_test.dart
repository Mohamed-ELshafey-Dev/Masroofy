import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/features/analytics/presentation/utils/analytics_category_tint.dart';

void main() {
  group('analyticsCategoryTint', () {
    const primary = Color(0xFF0066CC);
    const surface = Color(0xFFF5F5F7);
    const steps = <double>[0, 0.45, 0.25, 0.65];

    test('blends primary toward the section surface in the expected steps', () {
      for (var i = 0; i < 8; i++) {
        expect(
          analyticsCategoryTint(primary: primary, surface: surface, index: i),
          Color.lerp(primary, surface, steps[i % steps.length]),
        );
      }
    });

    test('repeats every four categories with distinct adjacent shades', () {
      final tints = [
        for (var i = 0; i < 8; i++)
          analyticsCategoryTint(primary: primary, surface: surface, index: i),
      ];

      for (var i = 0; i < 4; i++) {
        expect(tints[i], tints[i + 4]);
      }
      for (var i = 1; i < tints.length; i++) {
        expect(tints[i], isNot(tints[i - 1]));
      }
    });
  });
}
