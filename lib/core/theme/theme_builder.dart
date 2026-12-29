import 'package:material_ui/material_ui.dart';

import 'app_color_tokens.dart';
import 'input_decoration_theme.dart';
import 'text_theme.dart';

/// Builds a [ThemeData] from shared Apple-surface tokens and [scheme].
ThemeData buildTheme({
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
    extensions: const <ThemeExtension<dynamic>>[AppColorTokens.standard],
    scaffoldBackgroundColor: scaffoldBackgroundColor,
    canvasColor: scaffoldBackgroundColor,
    dividerColor: hairline,
    textTheme: buildTextTheme(scheme),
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
    dividerTheme: DividerThemeData(color: hairline, thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: cardColor,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
    ),
    inputDecorationTheme: buildInputDecorationTheme(
      scheme: scheme,
      fillColor: inputFillColor,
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
