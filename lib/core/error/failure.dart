/// Machine-readable reason for a [ValidationFailure]; presentation localizes it.
enum ValidationCode {
  /// The transaction amount is zero or negative.
  amountNotPositive,

  /// The transaction category is blank.
  categoryEmpty,

  /// The transaction id is zero or negative.
  invalidId,
}

/// Base type for structured failures; sealed so every `switch` is exhaustive.
sealed class Failure {
  /// Developer-facing log text; never show it to users.
  final String message;
  final StackTrace? stackTrace;

  const Failure(this.message, {this.stackTrace});
}

/// Database operation failed.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.stackTrace});
}

/// User input validation failed; [code] is localized, [message] is for logs.
class ValidationFailure extends Failure {
  final ValidationCode code;

  const ValidationFailure(
    super.message, {
    required this.code,
    super.stackTrace,
  });
}

/// Unexpected/unrecoverable error — catch-all for truly unknown issues.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {super.stackTrace});
}
