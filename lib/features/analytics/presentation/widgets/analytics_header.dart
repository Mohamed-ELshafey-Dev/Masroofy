import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../domain/entities/analytics_summary.dart';
import 'analytics_month_selector.dart';
import 'analytics_title.dart';
import 'analytics_totals.dart';

/// Dark top tile: title, month selector, and selected-month totals.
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
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AnalyticsTitle(),
              ),
              const SizedBox(height: 16),
              AnalyticsMonthSelector(
                selectedMonth: summary.selectedMonth,
                currentMonth: currentMonth,
                onMonthSelected: onMonthSelected,
              ),
              const SizedBox(height: 20),
              AnalyticsTotals(summary: summary),
            ],
          ),
        ),
      ),
    );
  }
}
