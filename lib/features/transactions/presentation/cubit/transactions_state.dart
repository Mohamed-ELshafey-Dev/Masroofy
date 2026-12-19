import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/value_objects/transactions_filter.dart';

/// State contract for [TransactionsCubit]; sealed for exhaustive switches.
sealed class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any load has been attempted.
class TransactionsInitial extends TransactionsState {
  const TransactionsInitial();
}

/// A load is in progress.
class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

/// The repository returned an empty list.
class TransactionsEmpty extends TransactionsState {
  const TransactionsEmpty();
}

/// There are transactions, but none match the active filter.
class TransactionsFilteredEmpty extends TransactionsState {
  final TransactionsFilter filter;

  const TransactionsFilteredEmpty(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// A delete failed while the active filter hides every transaction.
///
/// Extends [TransactionsFilteredEmpty] so the filtered-empty screen (and its
/// clear-filters action) stays visible while the failure drives the SnackBar.
class TransactionsFilteredActionFailed extends TransactionsFilteredEmpty {
  final Failure failure;

  const TransactionsFilteredActionFailed(super.filter, this.failure);

  @override
  List<Object?> get props => [...super.props, failure];
}

/// The repository returned at least one transaction.
class TransactionsLoaded extends TransactionsState {
  final List<TransactionEntity> transactions;

  const TransactionsLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

/// A delete failed; the previous list is kept so the screen stays populated.
///
/// Because this is a [TransactionsLoaded], consumers that need to report the
/// failure must match this case before [TransactionsLoaded].
class TransactionsActionFailed extends TransactionsLoaded {
  final Failure failure;

  const TransactionsActionFailed(super.transactions, this.failure);

  @override
  List<Object?> get props => [...super.props, failure];
}

/// Operation failed; holds [Failure] so the UI can localize it.
class TransactionsError extends TransactionsState {
  final Failure failure;

  const TransactionsError(this.failure);

  @override
  List<Object?> get props => [failure];
}
