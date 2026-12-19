import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/money_parser.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/add_transaction_usecase.dart';
import 'add_transaction_input.dart';
import 'add_transaction_state.dart';

/// Maps [AddTransactionUseCase] results to [AddTransactionState]; each form
/// screen owns its instance.
@injectable
class AddTransactionCubit extends Cubit<AddTransactionState> {
  final AddTransactionUseCase _addTransaction;

  AddTransactionCubit(this._addTransaction)
    : super(const AddTransactionEditing());

  /// Parses [AddTransactionInput.amountText] and saves the resulting
  /// transaction; ignores re-entrant submits while one is already in flight.
  /// Invalid amount text emits an invalid-amount failure without submitting or
  /// calling the use case.
  Future<void> submit(AddTransactionInput input) async {
    if (state is AddTransactionSubmitting) return;
    final amountMinor = MoneyParser.parseToMinor(
      input.amountText,
      input.currencyCode,
    );
    if (amountMinor == null) {
      // Fresh failure each time so repeated invalid submits are not deduplicated.
      emit(
        AddTransactionFailure(
          ValidationFailure(
            'Invalid amount',
            code: ValidationCode.amountInvalid,
          ),
        ),
      );
      return;
    }
    final trimmedDescription = input.description.trim();
    final transaction = TransactionEntity(
      amountMinor: amountMinor,
      currencyCode: input.currencyCode,
      description: trimmedDescription.isEmpty ? null : trimmedDescription,
      category: input.category,
      type: input.type,
      date: input.date,
    );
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
