import 'package:material_ui/material_ui.dart';

import 'theme_builder.dart';
import 'theme_colors.dart';

/// Builds the light theme from Apple light-surface tokens.
ThemeData buildLightTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: ThemeColors.primaryLight,
        brightness: Brightness.light,
      ).copyWith(
        primary: ThemeColors.primaryLight,
        onPrimary: ThemeColors.canvasLight,
        secondary: ThemeColors.primaryLight,
        onSecondary: ThemeColors.canvasLight,
        error: ThemeColors.errorLight,
        onError: ThemeColors.canvasLight,
        surface: ThemeColors.canvasLight,
        onSurface: ThemeColors.inkLight,
        onSurfaceVariant: ThemeColors.inkSecondaryLight,
        outline: ThemeColors.hairlineLight,
        outlineVariant: ThemeColors.hairlineLight,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: ThemeColors.canvasLight,
        surfaceContainerLow: ThemeColors.surfacePearlLight,
        surfaceContainer: ThemeColors.canvasLight,
        surfaceContainerHigh: ThemeColors.canvasParchmentLight,
        surfaceContainerHighest: ThemeColors.canvasParchmentLight,
      );

  return buildTheme(
    scheme: scheme,
    scaffoldBackgroundColor: ThemeColors.canvasLight,
    cardColor: ThemeColors.canvasLight,
    inputFillColor: ThemeColors.canvasLight,
  );
}
