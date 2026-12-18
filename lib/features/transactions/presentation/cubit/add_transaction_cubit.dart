import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/add_transaction_usecase.dart';
import 'add_transaction_state.dart';

/// Maps [AddTransactionUseCase] results to [AddTransactionState]; each form
/// screen owns its instance.
@injectable
class AddTransactionCubit extends Cubit<AddTransactionState> {
  final AddTransactionUseCase _addTransaction;

  AddTransactionCubit(this._addTransaction) : super(const AddTransactionEditing());

  /// Validates and saves [transaction]; ignores re-entrant submits while one
  /// is already in flight.
  Future<void> submit(TransactionEntity transaction) async {
    if (state is AddTransactionSubmitting) return;
    emit(const AddTransactionSubmitting());
    final result = await _addTransaction(transaction);
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(AddTransactionSuccess(data));
      case Failed(:final failure):
        emit(AddTransactionFailure(failure));
    }
  }
}
