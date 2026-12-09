import 'failure.dart';

/// Sealed success/failure wrapper for cross-layer returns.
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

/// Named `Failed`, not `Error`, to avoid shadowing `dart:core`'s `Error`.
class Failed<T> extends Result<T> {
  final Failure failure;
  const Failed(this.failure);
}
