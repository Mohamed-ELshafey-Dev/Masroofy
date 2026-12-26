import 'package:flutter/material.dart';

/// Returns a readable primary tint for categories in both light and dark mode.
///
/// Blending primary toward onSurface gives shades of the accent: darker on
/// light surfaces and lighter on dark surfaces.
Color analyticsCategoryTint({
  required Color primary,
  required Color onSurface,
  required int index,
}) {
  const steps = <double>[
    0,
    0.22,
    0.44,
    0.12,
    0.34,
    0.56,
    0.06,
    0.28,
    0.50,
    0.68,
  ];
  final step = steps[index % steps.length];
  return Color.lerp(primary, onSurface, step) ?? primary;
}
