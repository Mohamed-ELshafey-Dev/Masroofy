import 'package:material_ui/material_ui.dart';

import 'theme_builder.dart';
import 'theme_colors.dart';

/// Builds the dark theme from Apple dark-surface tokens.
ThemeData buildDarkTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: ThemeColors.primaryDark,
        brightness: Brightness.dark,
      ).copyWith(
        primary: ThemeColors.primaryDark,
        onPrimary: ThemeColors.canvasLight,
        secondary: ThemeColors.primaryDark,
        onSecondary: ThemeColors.canvasLight,
        error: ThemeColors.errorDark,
        onError: ThemeColors.canvasLight,
        surface: ThemeColors.canvasDark,
        onSurface: ThemeColors.inkDark,
        onSurfaceVariant: ThemeColors.inkSecondaryDark,
        outline: ThemeColors.hairlineDark,
        outlineVariant: ThemeColors.hairlineDark,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: ThemeColors.canvasDark,
        surfaceContainerLow: ThemeColors.surfaceElevatedDark,
        surfaceContainer: ThemeColors.surfaceElevatedDark,
        surfaceContainerHigh: ThemeColors.surfaceElevatedDark2,
        surfaceContainerHighest: ThemeColors.surfaceElevatedDark2,
      );

  return buildTheme(
    scheme: scheme,
    scaffoldBackgroundColor: ThemeColors.canvasDark,
    cardColor: ThemeColors.surfaceElevatedDark,
    inputFillColor: ThemeColors.surfaceElevatedDark,
  );
}
