import 'package:material_ui/material_ui.dart';

/// Returns a readable primary tint for categories in both light and dark mode.
///
/// Blending primary toward the section surface gives alternating, clearly
/// distinct shades of the accent.
Color analyticsCategoryTint({
  required Color primary,
  required Color surface,
  required int index,
}) {
  const steps = <double>[0, 0.45, 0.25, 0.65];
  final step = steps[index % steps.length];
  return Color.lerp(primary, surface, step) ?? primary;
}
