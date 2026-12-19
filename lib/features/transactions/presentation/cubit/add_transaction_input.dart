import '../../../../core/utils/transaction_type.dart';

/// Immutable raw form values passed to [AddTransactionCubit.submit].
class AddTransactionInput {
  final String amountText;
  final String currencyCode;
  final String description;
  final String category;
  final TransactionType type;
  final DateTime date;

  const AddTransactionInput({
    required this.amountText,
    required this.currencyCode,
    required this.description,
    required this.category,
    required this.type,
    required this.date,
  });
}
