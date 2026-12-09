import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/transaction_entity.dart';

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

/// A load or delete operation is in progress.
class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

/// The repository returned an empty list.
class TransactionsEmpty extends TransactionsState {
  const TransactionsEmpty();
}

/// The repository returned at least one transaction.
class TransactionsLoaded extends TransactionsState {
  final List<TransactionEntity> transactions;

  const TransactionsLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

/// Operation failed; holds [Failure] so the UI can localize it.
class TransactionsError extends TransactionsState {
  final Failure failure;

  const TransactionsError(this.failure);

  @override
  List<Object?> get props => [failure];
}
