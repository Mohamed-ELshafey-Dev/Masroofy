import 'package:material_ui/material_ui.dart';

/// Shared input decoration theme with 11px radius and scheme-colored borders.
InputDecorationTheme buildInputDecorationTheme({
  required ColorScheme scheme,
  required Color fillColor,
}) {
  final hairline = scheme.outlineVariant;
  final inputRadius = BorderRadius.circular(11);
  return InputDecorationTheme(
    filled: true,
    fillColor: fillColor,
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
  );
}
