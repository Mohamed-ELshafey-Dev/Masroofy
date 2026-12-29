import 'package:material_ui/material_ui.dart';

/// App text theme built from [scheme] tokens.
TextTheme buildTextTheme(ColorScheme scheme) {
  final primary = scheme.onSurface;
  final secondary = scheme.onSurfaceVariant;
  return TextTheme(
    displayLarge: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w600,
      height: 1.47,
      letterSpacing: -0.374,
      color: primary,
    ),
    displayMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w400,
      height: 1.14,
      letterSpacing: 0.196,
      color: primary,
    ),
    headlineSmall: TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      height: 1.19,
      letterSpacing: 0.231,
      color: primary,
    ),
    titleLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.24,
      letterSpacing: -0.374,
      color: primary,
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.24,
      letterSpacing: -0.374,
      color: primary,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.29,
      letterSpacing: -0.224,
      color: primary,
    ),
    bodyLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w400,
      height: 1.47,
      letterSpacing: -0.374,
      color: primary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.43,
      letterSpacing: -0.224,
      color: secondary,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.3,
      letterSpacing: -0.12,
      color: secondary,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.29,
      letterSpacing: -0.224,
      color: primary,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.0,
      letterSpacing: -0.12,
      color: secondary,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.0,
      letterSpacing: -0.12,
      color: secondary,
    ),
  );
}
