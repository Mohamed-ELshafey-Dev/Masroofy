/// App-wide constants.
abstract final class AppConstants {
  static const String appName = 'Masroofy';
  static const String appNameAr = 'مصروفي';
  static const String appVersion = '1.0.0';

  /// Supported app languages; Arabic is the RTL-first fallback.
  static const List<String> supportedLanguageCodes = ['en', 'ar'];
  static const String fallbackLanguageCode = 'ar';

  /// Default currency codes — ISO 4217
  static const String defaultCurrency = 'EGP';
  static const List<String> supportedCurrencies = [
    'EGP', // Egyptian Pound
    'SAR', // Saudi Riyal
    'USD', // US Dollar
    'AED', // UAE Dirham
    'KWD', // Kuwaiti Dinar
  ];

  /// Maximum note length in Unicode code points, enforced by
  /// AddTransactionUseCase. The Drift column allows twice as many UTF-16 units
  /// so every accepted note fits.
  static const int maxDescriptionLength = 500;

  /// Default spending categories; users can customize later (premium).
  static const List<String> defaultCategories = [
    '🍔 Food & Drinks',
    '🚗 Transport',
    '🏠 Rent & Housing',
    '📱 Bills & Subscriptions',
    '🛒 Shopping',
    '💊 Health',
    '🎓 Education',
    '🎮 Entertainment',
    '💰 Salary',
    '📈 Investments',
    '🎁 Gifts',
    '❓ Other',
  ];

  /// Arabic category names — mapped 1:1 with [defaultCategories].
  static const List<String> defaultCategoriesAr = [
    '🍔 أكل ومشروبات',
    '🚗 مواصلات',
    '🏠 إيجار وسكن',
    '📱 فواتير واشتراكات',
    '🛒 تسوق',
    '💊 صحة',
    '🎓 تعليم',
    '🎮 ترفيه',
    '💰 مرتب',
    '📈 استثمارات',
    '🎁 هدايا',
    '❓ أخرى',
  ];
}
