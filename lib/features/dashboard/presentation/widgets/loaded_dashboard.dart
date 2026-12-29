import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/dashboard_summary.dart';
import 'recent_transactions_card.dart';
import 'stat_card.dart';

/// Loaded dashboard: balance card, income/expense cards, add CTA, recent list.
class LoadedDashboard extends StatelessWidget {
  final DashboardSummary summary;
  final VoidCallback onAdd;

  const LoadedDashboard({
    super.key,
    required this.summary,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final hairline = BorderSide(color: scheme.outlineVariant);
    final cardDecoration = BoxDecoration(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      border: Border.fromBorderSide(hairline),
    );

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const ValueKey('dashboard-balance'),
            padding: const EdgeInsetsDirectional.all(20),
            decoration: cardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.balance,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MoneyText(
                      summary.balanceMinor,
                      summary.currencyCode,
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  key: const ValueKey('dashboard-income'),
                  label: l10n.totalIncome,
                  icon: Icons.add_circle_outline,
                  amount: MoneyText(
                    summary.totalIncomeMinor,
                    summary.currencyCode,
                    showSign: true,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  key: const ValueKey('dashboard-expense'),
                  label: l10n.totalExpense,
                  icon: Icons.remove_circle_outline,
                  amount: MoneyText(
                    -summary.totalExpenseMinor,
                    summary.currencyCode,
                    showSign: true,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('dashboard-add-transaction'),
            onPressed: onAdd,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.add),
            label: Text(l10n.addTransaction),
          ),
          if (summary.recentTransactions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              l10n.recentTransactions,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            RecentTransactionsCard(transactions: summary.recentTransactions),
          ],
        ],
      ),
    );
  }
}
