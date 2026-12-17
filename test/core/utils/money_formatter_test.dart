import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/currency_info.dart';
import 'package:masroofy/core/utils/money_formatter.dart';

void main() {
  group('CurrencyInfo', () {
    test('returns 2 fraction digits for EGP, SAR, USD and AED', () {
      for (final code in ['EGP', 'SAR', 'USD', 'AED']) {
        expect(CurrencyInfo.fractionDigits(code), 2, reason: code);
      }
    });

    test('returns 3 fraction digits for KWD', () {
      expect(CurrencyInfo.fractionDigits('KWD'), 3);
    });

    test('accepts lowercase codes', () {
      expect(CurrencyInfo.fractionDigits('kwd'), 3);
      expect(CurrencyInfo.isSupported('egp'), isTrue);
    });

    test('falls back to 2 fraction digits for unknown codes', () {
      expect(CurrencyInfo.fractionDigits('XYZ'), 2);
      expect(CurrencyInfo.isSupported('XYZ'), isFalse);
    });
  });

  group('MoneyFormatter', () {
    test('formats a two-decimal amount with grouping and code', () {
      expect(MoneyFormatter.format(123450, 'EGP'), '1,234.50 EGP');
      expect(MoneyFormatter.format(100, 'EGP'), '1.00 EGP');
      expect(MoneyFormatter.format(0, 'EGP'), '0.00 EGP');
    });

    test('formats three-decimal currencies', () {
      expect(MoneyFormatter.format(1234567, 'KWD'), '1,234.567 KWD');
      expect(MoneyFormatter.format(1, 'KWD'), '0.001 KWD');
    });

    test('formats negatives with a leading minus', () {
      expect(MoneyFormatter.format(-123450, 'EGP'), '-1,234.50 EGP');
    });

    test('adds a plus sign only when requested and positive', () {
      expect(
        MoneyFormatter.format(123450, 'EGP', showSign: true),
        '+1,234.50 EGP',
      );
      expect(
        MoneyFormatter.format(-123450, 'EGP', showSign: true),
        '-1,234.50 EGP',
      );
      expect(MoneyFormatter.format(0, 'EGP', showSign: true), '0.00 EGP');
    });

    test('uses Western digits only', () {
      final formatted = MoneyFormatter.format(123450, 'EGP');
      expect(RegExp(r'[٠-٩۰-۹]').hasMatch(formatted), isFalse);
    });

    test('falls back to two fraction digits for unknown codes', () {
      expect(MoneyFormatter.format(1234, 'XYZ'), '12.34 XYZ');
    });
  });
}
