import 'package:material_ui/material_ui.dart';

import 'dark_theme.dart';
import 'light_theme.dart';

/// Theme tokens; DESIGN-apple.md is the source of truth and must change first.
abstract final class AppTheme {
  /// Light theme built from Apple light-surface tokens.
  static ThemeData get light => buildLightTheme();

  /// Dark theme built from Apple dark-surface tokens.
  static ThemeData get dark => buildDarkTheme();
}
