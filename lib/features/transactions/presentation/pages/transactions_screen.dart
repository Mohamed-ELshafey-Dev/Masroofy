import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../core/widgets/app_choice_chip.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../widgets/transaction_row.dart';

/// Transactions list with search, type filter chips, swipe/menu delete, and
/// separate loading/empty/filtered-empty/error states.
class TransactionsScreen extends StatefulWidget {
  /// Optional injected cubit (tests); when null the screen resolves it from DI.
  final TransactionsCubit? cubit;

  const TransactionsScreen({super.key, this.cubit});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late final TransactionsCubit _cubit;
  late final bool _ownsCubit;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _ownsCubit = false;
      _cubit = widget.cubit!;
    } else {
      _ownsCubit = true;
      _cubit = getIt<TransactionsCubit>();
    }
    _cubit.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final current = _cubit.filter;
    final filter = value.trim().isEmpty
        ? current.copyWith(clearQuery: true)
        : current.copyWith(query: value);
    _cubit.setFilter(filter);
    setState(() {});
  }

  void _selectType(TransactionType? type) {
    final current = _cubit.filter;
    _cubit.setFilter(
      type == null ? current.copyWith(clearType: true) : current.copyWith(type: type),
    );
    setState(() {});
  }

  void _clearFilters() {
    _searchController.clear();
    _cubit.clearFilter();
    setState(() {});
  }

  Future<bool> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteTransaction),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(44, 44),
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _requestDelete(TransactionEntity transaction) async {
    final id = transaction.id;
    if (id == null || !mounted) return;
    final confirmed = await _confirmDelete();
    if (!confirmed || !mounted) return;
    await _cubit.delete(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<TransactionsCubit, TransactionsState>(
        listenWhen: (previous, current) =>
            current is TransactionsActionFailed && previous != current,
        listener: (context, state) {
          if (state is TransactionsActionFailed) {
            final loc = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.failure.localized(loc))),
              );
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.transactions)),
          body: BlocBuilder<TransactionsCubit, TransactionsState>(
            builder: (context, state) => switch (state) {
              TransactionsInitial() ||
              TransactionsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              TransactionsEmpty() => const _EmptyState(),
              TransactionsFilteredEmpty() => _buildFilteredBody(
                context,
                _FilteredEmptyState(onClearFilters: _clearFilters),
              ),
              TransactionsActionFailed(:final transactions) => _buildFilteredBody(
                context,
                _TransactionList(
                  transactions: transactions,
                  onDeleteRequested: _requestDelete,
                ),
              ),
              TransactionsLoaded(:final transactions) => _buildFilteredBody(
                context,
                _TransactionList(
                  transactions: transactions,
                  onDeleteRequested: _requestDelete,
                ),
              ),
              TransactionsError(:final failure) => _ErrorState(
                failure: failure,
                onRetry: _cubit.load,
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilteredBody(BuildContext context, Widget body) {
    return Column(
      children: [
        _buildFilterHeader(context),
        Expanded(child: body),
      ],
    );
  }

  Widget _buildFilterHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedType = _cubit.filter.type;
    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    final focusedPillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: scheme.primary, width: 2),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
          child: TextField(
            key: const ValueKey('transactions-search'),
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: _onQueryChanged,
            decoration: InputDecoration(
              hintText: l10n.search,
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              isDense: true,
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              constraints: const BoxConstraints(minHeight: 44),
              filled: true,
              fillColor: scheme.surface,
              border: pillBorder,
              enabledBorder: pillBorder,
              focusedBorder: focusedPillBorder,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          child: Row(
            children: [
              AppChoiceChip(
                key: const ValueKey('filter-all'),
                label: l10n.all,
                selected: selectedType == null,
                onTap: () => _selectType(null),
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                key: const ValueKey('filter-income'),
                label: l10n.income,
                selected: selectedType == TransactionType.income,
                onTap: () => _selectType(TransactionType.income),
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                key: const ValueKey('filter-expense'),
                label: l10n.expense,
                selected: selectedType == TransactionType.expense,
                onTap: () => _selectType(TransactionType.expense),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _TransactionList extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final Future<void> Function(TransactionEntity) onDeleteRequested;

  const _TransactionList({
    required this.transactions,
    required this.onDeleteRequested,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      itemCount: transactions.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        thickness: 1,
        color: scheme.outlineVariant,
      ),
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final id = transaction.id ?? index;
        return Dismissible(
          key: ValueKey('transaction-dismissible-$id'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsetsDirectional.only(end: 20),
            color: scheme.surfaceContainerHigh,
            child: Icon(Icons.delete_outline, color: scheme.error),
          ),
          confirmDismiss: (_) async {
            await onDeleteRequested(transaction);
            // The watch stream removes the row on success; never let
            // Dismissible remove it optimistically because a failed delete
            // must leave the row in place.
            return false;
          },
          child: TransactionRow(
            key: ValueKey('transaction-row-$id'),
            transaction: transaction,
            trailing: PopupMenuButton<String>(
              key: ValueKey('transaction-menu-$id'),
              tooltip: l10n.deleteTransaction,
              icon: Icon(Icons.more_vert, color: scheme.onSurfaceVariant),
              onSelected: (_) => onDeleteRequested(transaction),
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(l10n.delete),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
          ],
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  final VoidCallback onClearFilters;

  const _FilteredEmptyState({required this.onClearFilters});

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
            Icon(Icons.search_off, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              l10n.noFilterResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onClearFilters,
              child: Text(l10n.clearFilter),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const _ErrorState({required this.failure, required this.onRetry});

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
