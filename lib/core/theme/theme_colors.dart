import 'package:material_ui/material_ui.dart';

/// Theme tokens; DESIGN-apple.md is the source of truth and must change first.
abstract final class ThemeColors {
  /// Action blue — the primary on light surfaces.
  static const Color primaryLight = Color(0xFF0066CC);

  /// Primary on dark surfaces; do not add a second accent.
  static const Color primaryDark = Color(0xFF2997FF);

  static const Color canvasLight = Color(0xFFFFFFFF);
  static const Color canvasParchmentLight = Color(0xFFF5F5F7);
  static const Color surfacePearlLight = Color(0xFFFAFAFC);

  static const Color inkLight = Color(0xFF1D1D1F);
  static const Color inkDark = Color(0xFFFFFFFF);

  static const Color canvasDark = Color(0xFF000000);
  static const Color surfaceElevatedDark = Color(0xFF1C1C1E);
  static const Color surfaceElevatedDark2 = Color(0xFF2C2C2E);

  /// Near-black tile 1 — dark editorial tiles in both themes.
  static const Color surfaceTile1 = Color(0xFF272729);

  /// Primary on dark tiles; Action Blue is too dark on tile 1.
  static const Color primaryOnDark = Color(0xFF2997FF);

  static const Color onDark = Color(0xFFFFFFFF);

  /// Muted copy on dark tiles.
  static const Color bodyMuted = Color(0xFFCCCCCC);

  static const Color hairlineLight = Color(0xFFE0E0E0);
  static const Color hairlineDark = Color(0xFF38383A);

  /// Secondary text and captions on light surfaces (~5.1:1 on white).
  static const Color inkSecondaryLight = Color(0xFF6E6E73);

  /// Secondary text and captions on the dark canvas (~6.3:1 on black).
  static const Color inkSecondaryDark = Color(0xFF98989D);

  /// Validation/destructive only — never income vs. expense.
  static const Color errorLight = Color(0xFFFF3B30);
  static const Color errorDark = Color(0xFFFF453A);
}
