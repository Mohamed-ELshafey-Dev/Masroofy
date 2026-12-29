import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../domain/entities/analytics_summary.dart';
import 'analytics_month_selector.dart';
import 'analytics_totals.dart';

/// Dark top tile: month selector and selected-month totals.
class AnalyticsHeader extends StatelessWidget {
  final AnalyticsSummary summary;
  final DateTime currentMonth;
  final ValueChanged<DateTime> onMonthSelected;

  const AnalyticsHeader({
    super.key,
    required this.summary,
    required this.currentMonth,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.colorTokens;
    return ColoredBox(
      color: tokens.surfaceTile1,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnalyticsMonthSelector(
              selectedMonth: summary.selectedMonth,
              currentMonth: currentMonth,
              onMonthSelected: onMonthSelected,
            ),
            const SizedBox(height: 24),
            AnalyticsTotals(summary: summary),
          ],
        ),
      ),
    );
  }
}
