import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:masroofy/features/analytics/presentation/utils/analytics_month_label.dart';
import 'package:masroofy/features/analytics/presentation/utils/analytics_percent.dart';

void main() {
  setUpAll(() => initializeDateFormatting());
  final arabicIndicDigits = RegExp(r'[٠-٩۰-۹]');

  group('analyticsPercent', () {
    test('returns 0 when the total is zero or negative', () {
      expect(analyticsPercent(100, 0), 0);
      expect(analyticsPercent(0, 0), 0);
      expect(analyticsPercent(100, -5), 0);
    });

    test('rounds the category share to a whole percentage', () {
      expect(analyticsPercent(50000, 173450), 29);
      expect(analyticsPercent(123450, 173450), 71);
      expect(analyticsPercent(1, 3), 33);
      expect(analyticsPercent(2, 3), 67);
    });

    test('never exceeds 100 percent', () {
      expect(analyticsPercent(200, 100), 100);
    });
  });

  group('analyticsMonthLabel', () {
    final august = DateTime(2026, 8);

    test('formats English month and year', () {
      expect(analyticsMonthLabel(august, 'en'), 'August 2026');
      expect(
        analyticsMonthLabel(
          august,
          'en',
          includeYear: false,
          abbreviated: true,
        ),
        'Aug',
      );
    });

    test('keeps Western year digits in Arabic and ar_EG', () {
      for (final locale in ['ar', 'ar_EG']) {
        final label = analyticsMonthLabel(august, locale);
        expect(label, contains('2026'));
        expect(arabicIndicDigits.hasMatch(label), isFalse);
      }
    });

    test('handles language tags with a hyphen and empty locale', () {
      final egypt = analyticsMonthLabel(august, 'ar-EG');
      expect(egypt, contains('2026'));
      expect(arabicIndicDigits.hasMatch(egypt), isFalse);
      expect(analyticsMonthLabel(august, ''), 'August 2026');
    });
  });
}
