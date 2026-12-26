import 'package:intl/intl.dart';

/// Formats a month name in [localeName] while keeping the year in Western
/// digits, including for Arabic locales that default to Arabic-Indic digits.
String analyticsMonthLabel(
  DateTime month,
  String localeName, {
  bool includeYear = true,
  bool abbreviated = false,
}) {
  final normalized = localeName.trim().isEmpty
      ? 'en'
      : localeName.replaceAll('-', '_');
  final monthName = DateFormat(
    abbreviated ? 'MMM' : 'MMMM',
    normalized,
  ).format(month);
  if (!includeYear) return monthName;
  return '$monthName ${month.year}';
}
