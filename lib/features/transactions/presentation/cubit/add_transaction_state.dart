import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';

/// State contract for [AddTransactionCubit]; sealed for exhaustive switches.
sealed class AddTransactionState extends Equatable {
  const AddTransactionState();

  @override
  List<Object?> get props => [];
}

/// The form is ready for input or editing after a failed submission.
class AddTransactionEditing extends AddTransactionState {
  const AddTransactionEditing();
}

/// The transaction is being persisted.
class AddTransactionSubmitting extends AddTransactionState {
  const AddTransactionSubmitting();
}

/// The transaction was saved with the given row [id].
class AddTransactionSuccess extends AddTransactionState {
  final int id;

  const AddTransactionSuccess(this.id);

  @override
  List<Object?> get props => [id];
}

/// Saving failed; holds [failure] so the form can localize it inline.
class AddTransactionFailure extends AddTransactionState {
  final Failure failure;

  const AddTransactionFailure(this.failure);

  @override
  List<Object?> get props => [failure];
}
