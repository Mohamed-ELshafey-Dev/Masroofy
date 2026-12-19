import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../widgets/delete_transaction_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/filtered_empty_state.dart';
import '../widgets/transaction_filter_header.dart';
import '../widgets/transaction_list.dart';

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
      type == null
          ? current.copyWith(clearType: true)
          : current.copyWith(type: type),
    );
    setState(() {});
  }

  void _clearFilters() {
    _searchController.clear();
    _cubit.clearFilter();
    setState(() {});
  }

  Future<void> _requestDelete(TransactionEntity transaction) async {
    final id = transaction.id;
    if (id == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const DeleteTransactionDialog(),
    );
    if (confirmed != true || !mounted) return;
    await _cubit.delete(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<TransactionsCubit, TransactionsState>(
        listenWhen: (previous, current) =>
            (current is TransactionsActionFailed ||
                current is TransactionsFilteredActionFailed) &&
            previous != current,
        listener: (context, state) {
          final failure = switch (state) {
            TransactionsActionFailed(:final failure) => failure,
            TransactionsFilteredActionFailed(:final failure) => failure,
            _ => null,
          };
          if (failure == null) return;
          final loc = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(failure.localized(loc))));
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.transactions)),
          body: BlocBuilder<TransactionsCubit, TransactionsState>(
            builder: (context, state) => switch (state) {
              TransactionsInitial() || TransactionsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              TransactionsEmpty() => const EmptyState(),
              TransactionsFilteredEmpty() => _buildFilteredBody(
                context,
                FilteredEmptyState(onClearFilters: _clearFilters),
              ),
              TransactionsActionFailed(:final transactions) =>
                _buildFilteredBody(
                  context,
                  TransactionList(
                    transactions: transactions,
                    onDeleteRequested: _requestDelete,
                  ),
                ),
              TransactionsLoaded(:final transactions) => _buildFilteredBody(
                context,
                TransactionList(
                  transactions: transactions,
                  onDeleteRequested: _requestDelete,
                ),
              ),
              TransactionsError(:final failure) => ErrorState(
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
        TransactionFilterHeader(
          controller: _searchController,
          selectedType: _cubit.filter.type,
          onQueryChanged: _onQueryChanged,
          onSelectType: _selectType,
        ),
        Expanded(child: body),
      ],
    );
  }
}
