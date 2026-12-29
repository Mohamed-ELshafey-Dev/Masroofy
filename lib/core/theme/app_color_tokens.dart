import 'package:material_ui/material_ui.dart';

import 'theme_colors.dart';

/// Design tokens that are not represented by [ColorScheme] slots.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color surfaceTile1;
  final Color primaryOnDark;
  final Color onDark;
  final Color bodyMuted;

  const AppColorTokens({
    required this.surfaceTile1,
    required this.primaryOnDark,
    required this.onDark,
    required this.bodyMuted,
  });

  /// Fixed dark-tile tokens shared by light and dark themes.
  static const AppColorTokens standard = AppColorTokens(
    surfaceTile1: ThemeColors.surfaceTile1,
    primaryOnDark: ThemeColors.primaryOnDark,
    onDark: ThemeColors.onDark,
    bodyMuted: ThemeColors.bodyMuted,
  );

  @override
  AppColorTokens copyWith({
    Color? surfaceTile1,
    Color? primaryOnDark,
    Color? onDark,
    Color? bodyMuted,
  }) {
    return AppColorTokens(
      surfaceTile1: surfaceTile1 ?? this.surfaceTile1,
      primaryOnDark: primaryOnDark ?? this.primaryOnDark,
      onDark: onDark ?? this.onDark,
      bodyMuted: bodyMuted ?? this.bodyMuted,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      surfaceTile1: Color.lerp(surfaceTile1, other.surfaceTile1, t)!,
      primaryOnDark: Color.lerp(primaryOnDark, other.primaryOnDark, t)!,
      onDark: Color.lerp(onDark, other.onDark, t)!,
      bodyMuted: Color.lerp(bodyMuted, other.bodyMuted, t)!,
    );
  }
}

extension AppColorTokensX on BuildContext {
  /// Theme tokens not represented by [ColorScheme].
  AppColorTokens get colorTokens =>
      Theme.of(this).extension<AppColorTokens>() ?? AppColorTokens.standard;
}
