import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/utils/money_parser.dart';

void main() {
  group('MoneyParser.normalize', () {
    test('converts Arabic-Indic digits to Western digits', () {
      expect(MoneyParser.normalize('١٢٣٤٥٦٧٨٩٠'), '1234567890');
    });

    test('converts Eastern Arabic-Indic digits to Western digits', () {
      expect(MoneyParser.normalize('\u06F1\u06F2\u06F3\u06F4\u06F5'), '12345');
    });

    test('converts Arabic decimal separator and comma to a dot', () {
      expect(MoneyParser.normalize('٣٫٥٠'), '3.50');
      expect(MoneyParser.normalize('1,5'), '1.5');
    });
  });

  group('MoneyParser.parseToMinor', () {
    test('parses a regular decimal amount', () {
      expect(MoneyParser.parseToMinor('12.34', 'EGP'), 1234);
      expect(MoneyParser.parseToMinor('0.1', 'EGP'), 10);
    });

    test('pads trailing zeros and empty fraction', () {
      expect(MoneyParser.parseToMinor('12.', 'EGP'), 1200);
      expect(MoneyParser.parseToMinor('.5', 'EGP'), 50);
      expect(MoneyParser.parseToMinor('1.5', 'EGP'), 150);
      expect(MoneyParser.parseToMinor('1.5', 'KWD'), 1500);
    });

    test('treats a comma as a decimal separator', () {
      expect(MoneyParser.parseToMinor('1,5', 'EGP'), 150);
    });

    test('accepts Arabic-Indic digits and separator', () {
      expect(MoneyParser.parseToMinor('٣٫٥٠', 'EGP'), 350);
      expect(MoneyParser.parseToMinor('١٢٣', 'EGP'), 12300);
      expect(MoneyParser.parseToMinor('\u06F1\u06F2\u06F3', 'EGP'), 12300);
    });

    test('rejects extra fraction digits instead of truncating or rounding', () {
      // Strict parsing rejects precision beyond the currency scale rather than
      // silently changing the user's amount.
      expect(MoneyParser.parseToMinor('1.999', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1.2345', 'KWD'), isNull);
    });

    test('accepts the strict valid format table', () {
      expect(MoneyParser.parseToMinor('0.1', 'EGP'), 10);
      expect(MoneyParser.parseToMinor('12.', 'EGP'), 1200);
      expect(MoneyParser.parseToMinor('1,5', 'EGP'), 150);
      expect(MoneyParser.parseToMinor('٣٫٥٠', 'EGP'), 350);
      expect(MoneyParser.parseToMinor('1234.50', 'EGP'), 123450);
    });

    test('rejects the strict invalid format table', () {
      expect(MoneyParser.parseToMinor('1,234', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1.234,50', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('abc', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1.2345', 'KWD'), isNull);
      expect(MoneyParser.parseToMinor('12345678901234567890', 'EGP'), isNull);
    });

    test('rejects comma followed by three trailing digits as thousands', () {
      // "1,234" on a 3-decimal currency like KWD is ambiguous: 1.234 KWD or
      // 1234 KWD. We never guess the user's intent, so reject the pattern.
      expect(MoneyParser.parseToMinor('1,234', 'KWD'), isNull);
    });

    test('handles ambiguous comma and decimal separators across currencies', () {
      final cases = <(String, String, int?)>[
        ('1,234', 'KWD', null),
        ('1,234', 'EGP', null),
        ('1,2345', 'KWD', null),
        ('1.234', 'KWD', 1234),
        ('1٫234', 'KWD', 1234),
        ('1,23', 'KWD', 1230),
        ('1,5', 'EGP', 150),
        ('1,500', 'KWD', null),
        ('١,٢٣٤', 'KWD', null),
        ('1234', 'KWD', 1234000),
      ];
      for (final (input, currency, expected) in cases) {
        expect(
          MoneyParser.parseToMinor(input, currency),
          expected,
          reason: '$input on $currency',
        );
      }
    });

    test('accepts surrounding whitespace and zero', () {
      expect(MoneyParser.parseToMinor(' 12.50 ', 'EGP'), 1250);
      expect(MoneyParser.parseToMinor('0', 'EGP'), 0);
    });

    test('rejects malformed input', () {
      expect(MoneyParser.parseToMinor('', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('   ', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('.', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('abc', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1.2.3', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1,5,5', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('-5', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('-0.5', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('1 000', 'EGP'), isNull);
    });

    test('rejects huge input instead of overflowing', () {
      expect(
        MoneyParser.parseToMinor('999999999999999999999999999', 'EGP'),
        isNull,
      );
      expect(MoneyParser.parseToMinor('9999999999999999', 'EGP'), isNull);
      expect(MoneyParser.parseToMinor('10000000000000', 'EGP'), isNull);
    });

    test('accepts the maximum supported amount', () {
      expect(
        MoneyParser.parseToMinor('9999999999999.99', 'EGP'),
        MoneyParser.maxMinorAmount,
      );
    });
  });
}
