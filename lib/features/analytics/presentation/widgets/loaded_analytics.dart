import 'package:material_ui/material_ui.dart';

import '../../domain/entities/analytics_summary.dart';
import 'analytics_header.dart';
import 'category_breakdown_section.dart';
import 'monthly_comparison_section.dart';

/// Loaded analytics layout: dark header tile, monthly bars, category section.
class LoadedAnalytics extends StatelessWidget {
  final AnalyticsSummary summary;
  final DateTime currentMonth;
  final ValueChanged<DateTime> onMonthSelected;

  const LoadedAnalytics({
    super.key,
    required this.summary,
    required this.currentMonth,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).toLanguageTag();
    return SingleChildScrollView(
      key: const ValueKey('analytics-loaded-scroll'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnalyticsHeader(
            summary: summary,
            currentMonth: currentMonth,
            onMonthSelected: onMonthSelected,
          ),
          MonthlyComparisonSection(summary: summary, localeName: localeName),
          CategoryBreakdownSection(summary: summary),
        ],
      ),
    );
  }
}
