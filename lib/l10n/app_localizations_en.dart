// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Masroofy';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get transactions => 'Transactions';

  @override
  String get analytics => 'Analytics';

  @override
  String get settings => 'Settings';

  @override
  String get quickAdd => 'Quick Add';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get balance => 'Balance';

  @override
  String get totalIncome => 'Total Income';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get addTransaction => 'Add Transaction';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String get confirmDelete =>
      'Are you sure you want to delete this transaction?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get type => 'Type';

  @override
  String get amount => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get description => 'Description';

  @override
  String get date => 'Date';

  @override
  String get language => 'Language';

  @override
  String get currency => 'Currency';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get monthly => 'Monthly';

  @override
  String get weekly => 'Weekly';

  @override
  String get typeMessage => 'Type your expense...';

  @override
  String get transactionSaved => 'Transaction saved!';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get errorOccurred => 'Something went wrong';

  @override
  String get errorCouldNotComplete =>
      'Couldn\'t complete that. Please try again.';

  @override
  String get validationAmountNotPositive => 'Amount must be greater than zero';

  @override
  String get validationAmountInvalid =>
      'Enter a valid amount, like 1234.50 (no thousands separators)';

  @override
  String get validationCategoryEmpty => 'Category cannot be empty';

  @override
  String validationDescriptionTooLong(int max) {
    return 'Note must be at most $max characters';
  }

  @override
  String get validationInvalidId => 'Invalid transaction';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get all => 'All';

  @override
  String get clearFilter => 'Clear filters';

  @override
  String get noFilterResults => 'No transactions match your filters';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get followDevice => 'Follow device';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get currencyHelper =>
      'Changing currency only affects new transactions and dashboard totals. Existing amounts are never converted or relabeled.';

  @override
  String get retry => 'Retry';

  @override
  String get monthlyComparison => 'Monthly comparison';

  @override
  String get monthlyComparisonEmpty => 'No data in these months';

  @override
  String get byCategory => 'By category';

  @override
  String get categoryBreakdownEmpty => 'No expenses in this month';

  @override
  String get totalSpending => 'Total spending';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String percentLabel(int percent) {
    return '$percent%';
  }

  @override
  String monthlyBarSemantics(String month, String income, String expense) {
    return '$month: income $income, expense $expense';
  }

  @override
  String categoryShareSemantics(String category, String amount, int percent) {
    return '$category: $amount, $percent%';
  }

  @override
  String spendingDonutSemantics(String total, String categories) {
    return 'Total spending $total. Categories: $categories';
  }

  @override
  String get analyticsTitle => 'Analytics & Expenses';

  @override
  String get currentFinancialPeriod => 'Current financial period';

  @override
  String get monthlyComparisonSubtitle =>
      'Financial flow comparison for the last 4 months';

  @override
  String get monthlyIncome => 'Monthly income';

  @override
  String get expenses => 'Expenses';
}
