import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';

/// Selected-month income and expense totals on the dark header tile.
class AnalyticsTotals extends StatelessWidget {
  final AnalyticsSummary summary;

  const AnalyticsTotals({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.colorTokens;
    final l10n = AppLocalizations.of(context)!;
    final latest = summary.monthlyTotals.isEmpty
        ? null
        : summary.monthlyTotals.last;
    final incomeMinor = latest?.incomeMinor ?? 0;
    final expenseMinor = latest?.expenseMinor ?? 0;
    final amountStyle = theme.textTheme.displayMedium?.copyWith(
      color: tokens.onDark,
      fontWeight: FontWeight.w600,
      height: 1.1,
      letterSpacing: -0.374,
    );

    Widget stat({
      required Key key,
      required String label,
      required int amountMinor,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: tokens.bodyMuted,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MoneyText(
                key: key,
                amountMinor,
                summary.currencyCode,
                style: amountStyle,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: stat(
              key: const ValueKey('analytics-total-income'),
              label: l10n.totalIncome,
              amountMinor: incomeMinor,
            ),
          ),
        ),
        Container(
          width: 1,
          height: 56,
          color: tokens.onDark.withValues(alpha: 0.2),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: stat(
              key: const ValueKey('analytics-total-expense'),
              label: l10n.totalExpense,
              amountMinor: expenseMinor,
            ),
          ),
        ),
      ],
    );
  }
}
