// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مصروفي';

  @override
  String get dashboard => 'الرئيسية';

  @override
  String get transactions => 'المعاملات';

  @override
  String get analytics => 'التحليلات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get quickAdd => 'إضافة سريعة';

  @override
  String get income => 'دخل';

  @override
  String get expense => 'مصروف';

  @override
  String get balance => 'الرصيد';

  @override
  String get totalIncome => 'إجمالي الدخل';

  @override
  String get totalExpense => 'إجمالي المصروفات';

  @override
  String get recentTransactions => 'أحدث المعاملات';

  @override
  String get noTransactions => 'لا توجد معاملات بعد';

  @override
  String get addTransaction => 'إضافة معاملة';

  @override
  String get deleteTransaction => 'حذف المعاملة';

  @override
  String get confirmDelete => 'هل أنت متأكد من حذف هذه المعاملة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get type => 'النوع';

  @override
  String get amount => 'المبلغ';

  @override
  String get category => 'الفئة';

  @override
  String get description => 'الوصف';

  @override
  String get date => 'التاريخ';

  @override
  String get language => 'اللغة';

  @override
  String get currency => 'العملة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get search => 'بحث';

  @override
  String get filter => 'تصفية';

  @override
  String get monthly => 'شهري';

  @override
  String get weekly => 'أسبوعي';

  @override
  String get typeMessage => 'اكتب مصروفك...';

  @override
  String get transactionSaved => 'تم حفظ المعاملة!';

  @override
  String get transactionDeleted => 'تم حذف المعاملة';

  @override
  String get errorOccurred => 'حدث خطأ ما';

  @override
  String get errorCouldNotComplete =>
      'تعذّر إتمام العملية. يرجى المحاولة مرة أخرى.';

  @override
  String get validationAmountNotPositive => 'يجب أن يكون المبلغ أكبر من صفر';

  @override
  String get validationAmountInvalid =>
      'أدخل مبلغًا صحيحًا، مثل 1234.50 (من غير فاصل للآلاف)';

  @override
  String get validationCategoryEmpty => 'لا يمكن أن تكون الفئة فارغة';

  @override
  String validationDescriptionTooLong(int max) {
    return 'يجب ألا تتجاوز الملاحظة $max حرفًا';
  }

  @override
  String get validationInvalidId => 'المعاملة غير صالحة';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get all => 'الكل';

  @override
  String get clearFilter => 'مسح التصفية';

  @override
  String get noFilterResults => 'لا توجد معاملات تطابق التصفية';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get followDevice => 'حسب الجهاز';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get currencyHelper =>
      'تغيير العملة يؤثر فقط على المعاملات الجديدة وإجماليات لوحة الرئيسية. لا يتم تحويل المبالغ الحالية أو تغيير عملتها.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get monthlyComparison => 'المقارنة الشهرية';

  @override
  String get monthlyComparisonEmpty => 'لا توجد بيانات في هذه الأشهر';

  @override
  String get byCategory => 'حسب الفئة';

  @override
  String get categoryBreakdownEmpty => 'لا توجد مصروفات في هذا الشهر';

  @override
  String get totalSpending => 'إجمالي الإنفاق';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String percentLabel(int percent) {
    return '$percent%';
  }

  @override
  String monthlyBarSemantics(String month, String income, String expense) {
    return '$month: الدخل $income، المصروف $expense';
  }

  @override
  String categoryShareSemantics(String category, String amount, int percent) {
    return '$category: $amount، $percent%';
  }

  @override
  String spendingDonutSemantics(String total, String categories) {
    return 'إجمالي الإنفاق $total. الفئات: $categories';
  }

  @override
  String get analyticsTitle => 'التحليلات والمصروفات';

  @override
  String get currentFinancialPeriod => 'الفترة المالية الحالية';

  @override
  String get monthlyComparisonSubtitle => 'مقارنة التدفق المالي لآخر 4 أشهر';

  @override
  String get monthlyIncome => 'الدخل الشهري';

  @override
  String get expenses => 'المصروفات';
}
