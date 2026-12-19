import 'currency_info.dart';

/// Parses user amount text into integer minor units without floating point.
abstract final class MoneyParser {
  /// Upper bound keeps values safely inside 64-bit integers (~1 trillion).
  static const int maxMinorAmount = 999999999999999;

  /// Converts Arabic-Indic digits, Eastern Arabic-Indic digits, the Arabic
  /// decimal separator, and commas to Western digits and `.`.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        // Arabic-Indic digits ٠-٩
        buffer.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        // Eastern Arabic-Indic digits ۰-۹
        buffer.writeCharCode(0x30 + rune - 0x06F0);
      } else if (rune == 0x066B || rune == 0x002C) {
        // Arabic decimal separator or comma (used as decimal on Arabic keyboards)
        buffer.write('.');
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Returns minor units, or `null` when [input] is not a valid non-negative
  /// amount. Rejects more than one separator, fraction digits beyond the
  /// currency's scale, non-digit characters, and values above [maxMinorAmount].
  static int? parseToMinor(String input, String currencyCode) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // A comma followed by exactly three trailing digits is ambiguous on
    // 3-decimal currencies (e.g. KWD) and looks like a thousands separator.
    if (RegExp(r',[0-9\u0660-\u0669\u06F0-\u06F9]{3}$').hasMatch(trimmed)) {
      return null;
    }

    var separatorCount = 0;
    for (final rune in trimmed.runes) {
      if (rune == 0x002E || rune == 0x002C || rune == 0x066B) {
        separatorCount++;
      }
    }
    if (separatorCount > 1) return null;

    final normalized = normalize(trimmed);
    final parts = normalized.split('.');
    if (parts.length > 2) return null;

    final integerText = parts[0].isEmpty ? '0' : parts[0];
    final fractionText = parts.length == 2 ? parts[1] : '';

    if (!RegExp(r'^\d+$').hasMatch(integerText)) return null;
    if (fractionText.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionText)) {
      return null;
    }
    // "." alone is not a number.
    if (parts.length == 2 && parts[0].isEmpty && parts[1].isEmpty) return null;
    // Reject absurdly long integers before touching int.tryParse.
    if (integerText.length > 15) return null;

    final digits = CurrencyInfo.fractionDigits(currencyCode);
    if (fractionText.length > digits) return null;
    final paddedFraction = fractionText.padRight(digits, '0');

    final major = int.tryParse(integerText);
    final fraction = int.tryParse(
      paddedFraction.isEmpty ? '0' : paddedFraction,
    );
    if (major == null || fraction == null) return null;

    var factor = 1;
    for (var i = 0; i < digits; i++) {
      factor *= 10;
    }

    if (major > maxMinorAmount ~/ factor) return null;
    final minor = major * factor + fraction;
    if (minor > maxMinorAmount) return null;
    return minor;
  }
}
