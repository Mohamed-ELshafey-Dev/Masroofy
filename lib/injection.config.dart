// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import 'core/database/app_database.dart' as _i111;
import 'features/analytics/domain/usecases/get_analytics_summary_usecase.dart'
    as _i317;
import 'features/analytics/presentation/cubit/analytics_cubit.dart' as _i668;
import 'features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart'
    as _i894;
import 'features/dashboard/presentation/cubit/dashboard_cubit.dart' as _i676;
import 'features/settings/presentation/cubit/settings_cubit.dart' as _i837;
import 'features/transactions/data/repositories/transaction_repository_impl.dart'
    as _i298;
import 'features/transactions/domain/repositories/transaction_repository.dart'
    as _i783;
import 'features/transactions/domain/usecases/add_transaction_usecase.dart'
    as _i58;
import 'features/transactions/domain/usecases/delete_transaction_usecase.dart'
    as _i721;
import 'features/transactions/domain/usecases/filter_transactions_usecase.dart'
    as _i634;
import 'features/transactions/domain/usecases/watch_transactions_usecase.dart'
    as _i474;
import 'features/transactions/presentation/cubit/add_transaction_cubit.dart'
    as _i978;
import 'features/transactions/presentation/cubit/transactions_cubit.dart'
    as _i259;

// initializes the registration of main-scope dependencies inside of GetIt
_i174.GetIt init(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  gh.factory<_i317.GetAnalyticsSummaryUseCase>(
    () => const _i317.GetAnalyticsSummaryUseCase(),
  );
  gh.factory<_i894.GetDashboardSummaryUseCase>(
    () => const _i894.GetDashboardSummaryUseCase(),
  );
  gh.factory<_i837.SettingsCubit>(() => _i837.SettingsCubit());
  gh.factory<_i634.FilterTransactionsUseCase>(
    () => const _i634.FilterTransactionsUseCase(),
  );
  gh.lazySingleton<_i111.AppDatabase>(() => _i111.AppDatabase());
  gh.lazySingleton<_i783.TransactionRepository>(
    () => _i298.TransactionRepositoryImpl(gh<_i111.AppDatabase>()),
  );
  gh.factory<_i58.AddTransactionUseCase>(
    () => _i58.AddTransactionUseCase(gh<_i783.TransactionRepository>()),
  );
  gh.factory<_i721.DeleteTransactionUseCase>(
    () => _i721.DeleteTransactionUseCase(gh<_i783.TransactionRepository>()),
  );
  gh.factory<_i474.WatchTransactionsUseCase>(
    () => _i474.WatchTransactionsUseCase(gh<_i783.TransactionRepository>()),
  );
  gh.factory<_i978.AddTransactionCubit>(
    () => _i978.AddTransactionCubit(gh<_i58.AddTransactionUseCase>()),
  );
  gh.factory<_i668.AnalyticsCubit>(
    () => _i668.AnalyticsCubit(
      gh<_i474.WatchTransactionsUseCase>(),
      gh<_i317.GetAnalyticsSummaryUseCase>(),
    ),
  );
  gh.factory<_i259.TransactionsCubit>(
    () => _i259.TransactionsCubit(
      gh<_i474.WatchTransactionsUseCase>(),
      gh<_i721.DeleteTransactionUseCase>(),
      gh<_i634.FilterTransactionsUseCase>(),
    ),
  );
  gh.factory<_i676.DashboardCubit>(
    () => _i676.DashboardCubit(
      gh<_i474.WatchTransactionsUseCase>(),
      gh<_i894.GetDashboardSummaryUseCase>(),
    ),
  );
  return getIt;
}
