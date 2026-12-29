import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';
import 'analytics_section_message.dart';
import 'monthly_comparison_chart.dart';
import 'monthly_comparison_legend.dart';

/// Canvas section comparing income and expenses across the four-month window.
class MonthlyComparisonSection extends StatelessWidget {
  final AnalyticsSummary summary;
  final String localeName;

  const MonthlyComparisonSection({
    super.key,
    required this.summary,
    required this.localeName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final hasData = summary.monthlyTotals.any(
      (total) => total.incomeMinor > 0 || total.expenseMinor > 0,
    );

    return ColoredBox(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.monthlyComparison,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.monthlyComparisonSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (!hasData)
              AnalyticsSectionMessage(message: l10n.monthlyComparisonEmpty)
            else ...[
              MonthlyComparisonChart(
                monthlyTotals: summary.monthlyTotals,
                currencyCode: summary.currencyCode,
                localeName: localeName,
              ),
              const SizedBox(height: 16),
              MonthlyComparisonLegend(
                incomeColor: scheme.primary,
                expenseColor: scheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
