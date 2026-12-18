import 'package:masroofy/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:masroofy/injection.dart';

/// Registers the real DI graph for widget tests, optionally replacing the
/// transaction repository with a hand-written fake.
void configureTestDependencies({TransactionRepository? repository}) {
  getIt.reset();
  configureDependencies();
  if (repository != null) {
    if (getIt.isRegistered<TransactionRepository>()) {
      getIt.unregister<TransactionRepository>();
    }
    getIt.registerSingleton<TransactionRepository>(repository);
  }
}

void resetTestDependencies() {
  getIt.reset();
}
