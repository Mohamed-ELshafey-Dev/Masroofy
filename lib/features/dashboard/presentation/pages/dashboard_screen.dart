import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../../transactions/presentation/pages/add_transaction_screen.dart';
import '../../../transactions/presentation/widgets/transaction_row.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';

/// Dashboard with active-currency totals, mixed-currency recent transactions,
/// and an entry point to manual transaction entry.
class DashboardScreen extends StatefulWidget {
  /// Optional injected cubit (tests); when null the screen resolves it from DI.
  final DashboardCubit? cubit;

  const DashboardScreen({super.key, this.cubit});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardCubit _cubit;
  late final bool _ownsCubit;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _ownsCubit = false;
      _cubit = widget.cubit!;
    } else {
      _ownsCubit = true;
      _cubit = getIt<DashboardCubit>();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _cubit.load(currencyCode: _activeCurrencyCode(context));
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _activeCurrencyCode(BuildContext context) {
    final settings = context.read<SettingsCubit>().state;
    return switch (settings) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
  }

  void _openAddTransaction() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AddTransactionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsReady) {
            _cubit.setCurrencyCode(state.currencyCode);
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.dashboard)),
          body: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) => switch (state) {
              DashboardInitial() ||
              DashboardLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              DashboardEmpty() => _EmptyDashboard(onAdd: _openAddTransaction),
              DashboardLoaded(:final summary) => _LoadedDashboard(
                summary: summary,
                onAdd: _openAddTransaction,
              ),
              DashboardError(:final failure) => _ErrorDashboard(
                failure: failure,
                onRetry: () => _cubit.load(),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _LoadedDashboard extends StatelessWidget {
  final DashboardSummary summary;
  final VoidCallback onAdd;

  const _LoadedDashboard({required this.summary, required this.onAdd});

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
                child: _StatCard(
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
                child: _StatCard(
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
            Container(
              decoration: cardDecoration,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (
                    var i = 0;
                    i < summary.recentTransactions.length;
                    i++
                  ) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: scheme.outlineVariant,
                      ),
                    TransactionRow(
                      key: ValueKey(
                        'dashboard-recent-${summary.recentTransactions[i].id ?? i}',
                      ),
                      transaction: summary.recentTransactions[i],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget amount;

  const _StatCard({
    super.key,
    required this.label,
    required this.icon,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: amount,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDashboard extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyDashboard({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noTransactions,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('dashboard-add-transaction'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.addTransaction),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorDashboard extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const _ErrorDashboard({required this.failure, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              failure.localized(l10n),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
