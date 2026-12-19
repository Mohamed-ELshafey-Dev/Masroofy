import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_input.dart';

/// Builds form input for cubit tests; matches `_entity()` in the cubit test.
AddTransactionInput sampleAddTransactionInput({
  String amountText = '123.45',
  String currencyCode = 'EGP',
  String description = 'Lunch',
  String category = '🍔 Food & Drinks',
  TransactionType type = TransactionType.expense,
  DateTime? date,
}) {
  return AddTransactionInput(
    amountText: amountText,
    currencyCode: currencyCode,
    description: description,
    category: category,
    type: type,
    date: date ?? DateTime(2026, 8, 25),
  );
}
