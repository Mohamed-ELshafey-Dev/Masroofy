/// ISO 4217 currency metadata used for minor-unit conversion and display.
abstract final class CurrencyInfo {
  static const Map<String, int> _fractionDigits = {
    'EGP': 2,
    'SAR': 2,
    'USD': 2,
    'AED': 2,
    'KWD': 3,
  };

  /// Used for codes that are unknown or corrupt.
  static const int fallbackFractionDigits = 2;

  static int fractionDigits(String currencyCode) =>
      _fractionDigits[currencyCode.toUpperCase()] ?? fallbackFractionDigits;

  static bool isSupported(String currencyCode) =>
      _fractionDigits.containsKey(currencyCode.toUpperCase());
}
