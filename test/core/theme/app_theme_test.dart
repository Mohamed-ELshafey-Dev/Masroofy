import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/theme/app_theme.dart';

void main() {
  group('AppTheme.light', () {
    final theme = AppTheme.light;
    final scheme = theme.colorScheme;

    test('uses Apple design tokens', () {
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, const Color(0xFF0066CC));
      expect(scheme.error, const Color(0xFFFF3B30));
      expect(scheme.surface, const Color(0xFFFFFFFF));
      expect(scheme.onSurface, const Color(0xFF1D1D1F));
      expect(scheme.onSurfaceVariant, const Color(0xFF6E6E73));
      expect(scheme.outline, const Color(0xFFE0E0E0));
      expect(scheme.outlineVariant, const Color(0xFFE0E0E0));
      expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
    });

    test('cards are flat with 18px radius and a hairline border', () {
      final cardTheme = theme.cardTheme;
      expect(cardTheme.elevation, 0);
      expect(cardTheme.surfaceTintColor, Colors.transparent);
      final shape = cardTheme.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(18));
      expect(shape.side.color, const Color(0xFFE0E0E0));
      expect(shape.side.width, 1);
    });
  });

  group('AppTheme.dark', () {
    final theme = AppTheme.dark;
    final scheme = theme.colorScheme;

    test('uses Apple dark tokens', () {
      expect(scheme.brightness, Brightness.dark);
      expect(scheme.primary, const Color(0xFF2997FF));
      expect(scheme.error, const Color(0xFFFF453A));
      expect(scheme.surface, const Color(0xFF000000));
      expect(scheme.surfaceContainer, const Color(0xFF1C1C1E));
      expect(scheme.surfaceContainerHigh, const Color(0xFF2C2C2E));
      expect(scheme.onSurface, const Color(0xFFFFFFFF));
      expect(scheme.onSurfaceVariant, const Color(0xFF98989D));
      expect(scheme.outline, const Color(0xFF38383A));
      expect(scheme.outlineVariant, const Color(0xFF38383A));
      expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(theme.cardTheme.color, const Color(0xFF1C1C1E));
    });

    test('cards are flat with 18px radius and a hairline border', () {
      final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(theme.cardTheme.elevation, 0);
      expect(shape.borderRadius, BorderRadius.circular(18));
      expect(shape.side.color, const Color(0xFF38383A));
    });
  });

  test('both themes keep secondary text on ink-secondary', () {
    expect(
      AppTheme.light.textTheme.bodyMedium!.color,
      const Color(0xFF6E6E73),
    );
    expect(
      AppTheme.dark.textTheme.bodyMedium!.color,
      const Color(0xFF98989D),
    );
    expect(AppTheme.light.textTheme.bodyLarge!.fontSize, 17);
    expect(AppTheme.light.textTheme.bodyMedium!.fontSize, 14);
  });

  test('all tappable controls enforce a 44px minimum target', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final styles = <ButtonStyle?>[
        theme.filledButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
        theme.iconButtonTheme.style,
      ];
      for (final style in styles) {
        final minSize = style!.minimumSize!.resolve({})!;
        expect(minSize.width, greaterThanOrEqualTo(44));
        expect(minSize.height, greaterThanOrEqualTo(44));
      }
      expect(theme.listTileTheme.minTileHeight, greaterThanOrEqualTo(44));
    }
  });
}
