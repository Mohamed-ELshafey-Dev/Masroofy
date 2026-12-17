import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/localization/locale_resolver.dart';

void main() {
  const supported = [Locale('en'), Locale('ar')];

  test('matches a supported device language', () {
    expect(resolveAppLocale(const Locale('en', 'US'), supported), const Locale('en'));
    expect(resolveAppLocale(const Locale('ar', 'EG'), supported), const Locale('ar'));
  });

  test('falls back to Arabic for unsupported device languages', () {
    expect(resolveAppLocale(const Locale('fr'), supported), const Locale('ar'));
  });

  test('falls back to Arabic when the device locale is unknown', () {
    expect(resolveAppLocale(null, supported), const Locale('ar'));
  });
}
