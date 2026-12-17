import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/observers/app_bloc_observer.dart';

class _TestCubit extends Cubit<int> {
  _TestCubit() : super(0);

  void bump() => emit(state + 1);

  void fail() => addError(StateError('boom'), StackTrace.current);
}

void main() {
  test('AppBlocObserver handles lifecycle, changes and errors', () async {
    final previous = Bloc.observer;
    Bloc.observer = const AppBlocObserver();
    addTearDown(() => Bloc.observer = previous);

    final cubit = _TestCubit();
    cubit.bump();
    cubit.fail();
    await cubit.close();
  });
}
