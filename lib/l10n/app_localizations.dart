import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App name shown in the app bar and title
  ///
  /// In en, this message translates to:
  /// **'Masroofy'**
  String get appTitle;

  /// Bottom nav label for dashboard screen
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// Bottom nav label for transactions screen
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// Bottom nav label for analytics screen
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// Bottom nav label for settings screen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Label for the quick add FAB or screen
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAdd;

  /// Label for income transaction type
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// Label for expense transaction type
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// Label for current balance display
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// Label for total income summary
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// Label for total expense summary
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get totalExpense;

  /// Heading above the most recent transactions on the dashboard
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// Empty state message when no transactions exist
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// Button label to add a new transaction
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransaction;

  /// Button or action label to delete a transaction
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// Confirmation dialog message for deletion
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get confirmDelete;

  /// Generic cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Generic save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Label for the transaction type selector on the add form
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Label for transaction amount input field
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Label for transaction category field
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Label for transaction description field
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Label for transaction date field
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// Settings label for language toggle
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Settings label for currency selector
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// Settings label for dark/light mode toggle
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// Search bar placeholder
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Filter button label
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Label for monthly analytics view
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// Label for weekly analytics view
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// Placeholder for the chat-style quick add input
  ///
  /// In en, this message translates to:
  /// **'Type your expense...'**
  String get typeMessage;

  /// Snackbar message after saving a transaction
  ///
  /// In en, this message translates to:
  /// **'Transaction saved!'**
  String get transactionSaved;

  /// Snackbar message after deleting a transaction
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorOccurred;

  /// Generic error message when a database operation fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete that. Please try again.'**
  String get errorCouldNotComplete;

  /// Validation message when the transaction amount is zero or negative
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get validationAmountNotPositive;

  /// Validation message when the transaction amount text cannot be parsed
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount, like 1234.50 (no thousands separators)'**
  String get validationAmountInvalid;

  /// Validation message when the transaction category is blank
  ///
  /// In en, this message translates to:
  /// **'Category cannot be empty'**
  String get validationCategoryEmpty;

  /// Validation message when the transaction note exceeds the maximum length
  ///
  /// In en, this message translates to:
  /// **'Note must be at most {max} characters'**
  String validationDescriptionTooLong(int max);

  /// Validation message when a transaction id is zero or negative
  ///
  /// In en, this message translates to:
  /// **'Invalid transaction'**
  String get validationInvalidId;

  /// Placeholder message for screens not built yet
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Filter chip label for all transaction types
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Button that clears the active transaction filters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilter;

  /// Empty state when filters exclude every transaction
  ///
  /// In en, this message translates to:
  /// **'No transactions match your filters'**
  String get noFilterResults;

  /// Settings row label for theme selection
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Theme option that follows the device setting
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Language option that follows the device locale
  ///
  /// In en, this message translates to:
  /// **'Follow device'**
  String get followDevice;

  /// English language option label
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Arabic language option label
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// Helper text on the currency setting explaining its scope
  ///
  /// In en, this message translates to:
  /// **'Changing currency only affects new transactions and dashboard totals. Existing amounts are never converted or relabeled.'**
  String get currencyHelper;

  /// Button to retry a failed load
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Heading for the four-month bar chart section on Analytics
  ///
  /// In en, this message translates to:
  /// **'Monthly comparison'**
  String get monthlyComparison;

  /// Message in the monthly comparison section when all four months are zero
  ///
  /// In en, this message translates to:
  /// **'No data in these months'**
  String get monthlyComparisonEmpty;

  /// Heading for the category breakdown section on Analytics
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// Message in the category section when the selected month has no expenses
  ///
  /// In en, this message translates to:
  /// **'No expenses in this month'**
  String get categoryBreakdownEmpty;

  /// Label in the center of the category donut chart
  ///
  /// In en, this message translates to:
  /// **'Total spending'**
  String get totalSpending;

  /// Semantics label for the previous-month button
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// Semantics label for the next-month button
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// Percentage with a Western-digit value
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String percentLabel(int percent);

  /// Screen-reader label for one month's income and expense bars
  ///
  /// In en, this message translates to:
  /// **'{month}: income {income}, expense {expense}'**
  String monthlyBarSemantics(String month, String income, String expense);

  /// Screen-reader label for one category's amount and percentage
  ///
  /// In en, this message translates to:
  /// **'{category}: {amount}, {percent}%'**
  String categoryShareSemantics(String category, String amount, int percent);

  /// Screen-reader label for the category donut chart
  ///
  /// In en, this message translates to:
  /// **'Total spending {total}. Categories: {categories}'**
  String spendingDonutSemantics(String total, String categories);

  /// Analytics screen header title
  ///
  /// In en, this message translates to:
  /// **'Analytics & Expenses'**
  String get analyticsTitle;

  /// Caption under the selected month on Analytics
  ///
  /// In en, this message translates to:
  /// **'Current financial period'**
  String get currentFinancialPeriod;

  /// Subtitle under the Monthly comparison heading
  ///
  /// In en, this message translates to:
  /// **'Financial flow comparison for the last 4 months'**
  String get monthlyComparisonSubtitle;

  /// Legend label for income bars on Analytics
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get monthlyIncome;

  /// Legend label for expense bars on Analytics
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
