import 'package:equatable/equatable.dart';

import '../../../../core/utils/transaction_type.dart';

class TransactionEntity extends Equatable {
  final int? id;

  /// Amount in integer minor units (e.g. piastres for EGP).
  final int amountMinor;

  /// ISO 4217 currency code the amount is denominated in.
  final String currencyCode;
  final String? description;
  final String category;
  final TransactionType type;
  final DateTime date;
  final String? rawAiInput;

  const TransactionEntity({
    this.id,
    required this.amountMinor,
    required this.currencyCode,
    this.description,
    required this.category,
    required this.type,
    required this.date,
    this.rawAiInput,
  });

  @override
  List<Object?> get props => [
    id,
    amountMinor,
    currencyCode,
    description,
    category,
    type,
    date,
    rawAiInput,
  ];
}
