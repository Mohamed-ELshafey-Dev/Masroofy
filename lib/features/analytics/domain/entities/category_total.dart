import 'package:equatable/equatable.dart';

/// Total expenses for one category in the selected month and currency.
class CategoryTotal extends Equatable {
  final String category;

  /// Sum of expense transactions in the category, in minor units.
  final int amountMinor;

  const CategoryTotal({required this.category, required this.amountMinor});

  @override
  List<Object?> get props => [category, amountMinor];
}
