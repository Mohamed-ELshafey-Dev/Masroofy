import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

/// Global Bloc observer; logs lifecycle, transitions, and errors for debugging.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    developer.log('created ${bloc.runtimeType}', name: 'AppBlocObserver');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    developer.log(
      '${bloc.runtimeType} ${change.currentState} -> ${change.nextState}',
      name: 'AppBlocObserver',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    developer.log(
      '${bloc.runtimeType} error',
      name: 'AppBlocObserver',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    developer.log('closed ${bloc.runtimeType}', name: 'AppBlocObserver');
    super.onClose(bloc);
  }
}
