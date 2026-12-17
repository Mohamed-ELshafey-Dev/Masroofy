import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';

void main() {
  test('Failure subclasses preserve the original cause', () {
    final cause = Exception('root cause');

    final failures = <Failure>[
      DatabaseFailure('db', cause: cause),
      ValidationFailure('bad', code: ValidationCode.amountNotPositive, cause: cause),
      UnexpectedFailure('weird', cause: cause),
    ];

    for (final failure in failures) {
      expect(failure.cause, same(cause), reason: '${failure.runtimeType}');
    }
  });
}
