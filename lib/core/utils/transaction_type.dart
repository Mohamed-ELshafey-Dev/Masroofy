/// Income or expense; persisted as [label].
enum TransactionType {
  income,
  expense;

  /// Returns a lowercase label for database storage.
  String get label => name;

  /// Parses [value]; throws [ArgumentError] when unknown.
  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => throw ArgumentError('Unknown TransactionType: $value'),
    );
  }

  /// Like [fromString], but returns `null` for corrupt or legacy rows.
  static TransactionType? tryFromString(String value) {
    final normalized = value.toLowerCase();
    for (final type in values) {
      if (type.name == normalized) return type;
    }
    return null;
  }
}
