import 'currency_info.dart';

/// Formats integer minor units using Western digits in both app languages.
abstract final class MoneyFormatter {
  /// Example: `format(123450, 'EGP')` -> `1,234.50 EGP`.
  /// With [showSign], positive values get a leading `+`.
  static String format(
    int amountMinor,
    String currencyCode, {
    bool showSign = false,
  }) {
    final code = currencyCode.toUpperCase();
    final digits = CurrencyInfo.fractionDigits(code);
    final negative = amountMinor < 0;
    final absolute = amountMinor.abs();

    var factor = 1;
    for (var i = 0; i < digits; i++) {
      factor *= 10;
    }

    final major = absolute ~/ factor;
    final fraction = absolute % factor;
    final groupedMajor = _groupThousands(major.toString());
    final fractionText = digits == 0
        ? ''
        : '.${fraction.toString().padLeft(digits, '0')}';

    final sign = negative
        ? '-'
        : (showSign && amountMinor > 0 ? '+' : '');
    return '$sign$groupedMajor$fractionText $code';
  }

  static String _groupThousands(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
