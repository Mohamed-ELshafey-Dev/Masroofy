import 'dart:ui';

import '../utils/constants.dart';

/// Resolves the device locale to a supported app locale, falling back to
/// Arabic (RTL-first) when the device language is unsupported.
Locale resolveAppLocale(Locale? deviceLocale, Iterable<Locale> supportedLocales) {
  if (deviceLocale != null) {
    for (final locale in supportedLocales) {
      if (locale.languageCode == deviceLocale.languageCode) return locale;
    }
  }
  return const Locale(AppConstants.fallbackLanguageCode);
}
