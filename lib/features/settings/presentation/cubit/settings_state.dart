import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// Sealed settings state; [locale] is null while following the device locale.
sealed class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale? locale;
  final String currencyCode;

  const SettingsState({
    required this.themeMode,
    this.locale,
    required this.currencyCode,
  });

  @override
  List<Object?> get props => [themeMode, locale, currencyCode];
}

/// Current active settings values.
final class SettingsReady extends SettingsState {
  const SettingsReady({
    required super.themeMode,
    super.locale,
    required super.currencyCode,
  });

  SettingsReady copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool resetLocale = false,
    String? currencyCode,
  }) {
    return SettingsReady(
      themeMode: themeMode ?? this.themeMode,
      locale: resetLocale ? null : (locale ?? this.locale),
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }
}
