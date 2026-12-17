import 'package:flutter/material.dart';

/// Theme tokens; DESIGN-apple.md is the source of truth and must change first.
abstract final class AppTheme {
  /// Action blue — the primary on light surfaces.
  static const Color _primaryLight = Color(0xFF0066CC);

  /// Primary on dark surfaces; do not add a second accent.
  static const Color _primaryDark = Color(0xFF2997FF);

  static const Color _canvasLight = Color(0xFFFFFFFF);
  static const Color _canvasParchmentLight = Color(0xFFF5F5F7);
  static const Color _surfacePearlLight = Color(0xFFFAFAFC);

  static const Color _inkLight = Color(0xFF1D1D1F);
  static const Color _inkDark = Color(0xFFFFFFFF);

  static const Color _canvasDark = Color(0xFF000000);
  static const Color _surfaceElevatedDark = Color(0xFF1C1C1E);
  static const Color _surfaceElevatedDark2 = Color(0xFF2C2C2E);

  static const Color _hairlineLight = Color(0xFFE0E0E0);
  static const Color _hairlineDark = Color(0xFF38383A);

  /// Secondary text and captions on light surfaces (~5.1:1 on white).
  static const Color _inkSecondaryLight = Color(0xFF6E6E73);

  /// Secondary text and captions on the dark canvas (~6.3:1 on black).
  static const Color _inkSecondaryDark = Color(0xFF98989D);

  /// Validation/destructive only — never income vs. expense.
  static const Color _errorLight = Color(0xFFFF3B30);
  static const Color _errorDark = Color(0xFFFF453A);

  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: _primaryLight,
    brightness: Brightness.light,
  ).copyWith(
    primary: _primaryLight,
    onPrimary: _canvasLight,
    secondary: _primaryLight,
    onSecondary: _canvasLight,
    error: _errorLight,
    onError: _canvasLight,
    surface: _canvasLight,
    onSurface: _inkLight,
    onSurfaceVariant: _inkSecondaryLight,
    outline: _hairlineLight,
    outlineVariant: _hairlineLight,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: _canvasLight,
    surfaceContainerLow: _surfacePearlLight,
    surfaceContainer: _canvasLight,
    surfaceContainerHigh: _canvasParchmentLight,
    surfaceContainerHighest: _canvasParchmentLight,
  );

  static final ColorScheme _darkScheme =
      ColorScheme.fromSeed(
        seedColor: _primaryDark,
        brightness: Brightness.dark,
      ).copyWith(
        primary: _primaryDark,
        onPrimary: _canvasLight,
        secondary: _primaryDark,
        onSecondary: _canvasLight,
        error: _errorDark,
        onError: _canvasLight,
        surface: _canvasDark,
        onSurface: _inkDark,
        onSurfaceVariant: _inkSecondaryDark,
        outline: _hairlineDark,
        outlineVariant: _hairlineDark,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: _canvasDark,
        surfaceContainerLow: _surfaceElevatedDark,
        surfaceContainer: _surfaceElevatedDark,
        surfaceContainerHigh: _surfaceElevatedDark2,
        surfaceContainerHighest: _surfaceElevatedDark2,
      );

  static ThemeData get light => _buildTheme(
    scheme: _lightScheme,
    scaffoldBackgroundColor: _canvasLight,
    cardColor: _canvasLight,
    inputFillColor: _canvasLight,
  );

  static ThemeData get dark => _buildTheme(
    scheme: _darkScheme,
    scaffoldBackgroundColor: _canvasDark,
    cardColor: _surfaceElevatedDark,
    inputFillColor: _surfaceElevatedDark,
  );

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required Color inputFillColor,
  }) {
    final hairline = scheme.outlineVariant;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: hairline),
    );
    final inputRadius = BorderRadius.circular(11);
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      tapTargetSize: MaterialTapTargetSize.padded,
      elevation: const WidgetStatePropertyAll(0),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      canvasColor: scaffoldBackgroundColor,
      dividerColor: hairline,
      textTheme: _buildTextTheme(scheme),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.24,
          letterSpacing: -0.374,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(
        color: hairline,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        errorStyle: TextStyle(
          fontSize: 14,
          height: 1.43,
          letterSpacing: -0.224,
          color: scheme.error,
        ),
        helperStyle: TextStyle(
          fontSize: 14,
          height: 1.43,
          letterSpacing: -0.224,
          color: scheme.onSurfaceVariant,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          side: WidgetStatePropertyAll(BorderSide(color: scheme.primary)),
          foregroundColor: WidgetStatePropertyAll(scheme.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: buttonStyle.copyWith(
          foregroundColor: WidgetStatePropertyAll(scheme.primary),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.surfaceContainerLowest,
        side: BorderSide(color: hairline),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.29,
          letterSpacing: -0.224,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        showCheckmark: false,
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 44,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          height: 1.47,
          letterSpacing: -0.374,
          color: scheme.onSurface,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.43,
          letterSpacing: -0.224,
          color: scheme.onSurfaceVariant,
        ),
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
      ),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme scheme) {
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
}
