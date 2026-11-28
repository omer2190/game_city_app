// Smoke tests for the app's design tokens.
//
// The previous template "counter" test never matched this app (there is no
// counter and no `+` button), so it failed on every run.

import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/core/values/app_colors.dart';

void main() {
  group('AppColors', () {
    test('dark palette is opaque and distinct', () {
      const tokens = [
        AppColors.primaryDark,
        AppColors.secondaryDark,
        AppColors.neutralDark,
        AppColors.backgroundDark,
        AppColors.surfaceDark,
      ];

      for (final color in tokens) {
        expect(color.a, 1.0, reason: '$color should be fully opaque');
      }

      expect(
        AppColors.backgroundDark,
        isNot(equals(AppColors.primaryDark)),
        reason: 'background must not equal the accent colour',
      );
    });

    test('functional colours keep their semantic meaning', () {
      // Red-ish error, green-ish success.
      expect(AppColors.error.r, greaterThan(AppColors.error.g));
      expect(AppColors.success.g, greaterThan(AppColors.success.r));
    });
  });
}
