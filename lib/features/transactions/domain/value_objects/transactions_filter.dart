import 'package:equatable/equatable.dart';

import '../../../../core/utils/transaction_type.dart';

/// Filter criteria for the transactions list.
class TransactionsFilter extends Equatable {
  /// When non-null only transactions of this type match.
  final TransactionType? type;

  /// Free-text query matched case-insensitively against description and
  /// category. Blank queries are treated as absent.
  final String? query;

  const TransactionsFilter({this.type, this.query});

  static const TransactionsFilter none = TransactionsFilter();

  bool get isActive => type != null || _normalizedQuery.isNotEmpty;

  String get _normalizedQuery => (query ?? '').trim().toLowerCase();

  TransactionsFilter copyWith({
    TransactionType? type,
    String? query,
    bool clearType = false,
    bool clearQuery = false,
  }) {
    return TransactionsFilter(
      type: clearType ? null : (type ?? this.type),
      query: clearQuery ? null : (query ?? this.query),
    );
  }

  @override
  List<Object?> get props => [type, _normalizedQuery];
}
