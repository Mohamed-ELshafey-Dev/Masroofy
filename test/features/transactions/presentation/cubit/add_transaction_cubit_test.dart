import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_state.dart';

import '../../../../helpers/add_transaction_input_test_helpers.dart';
import '../../../../helpers/counting_add_transaction_usecase.dart';
import '../../../../helpers/fake_transaction_repository.dart';

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  late FakeTransactionRepository repository;
  late CountingAddTransactionUseCase useCase;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    useCase = CountingAddTransactionUseCase(repository);
  });

  AddTransactionCubit buildCubit() => AddTransactionCubit(useCase);

  group('AddTransactionCubit', () {
    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit success emits [Submitting, Success] with the saved id',
      build: buildCubit,
      act: (cubit) async {
        repository.saveResult = const Success(42);
        await cubit.submit(sampleAddTransactionInput());
      },
      expect: () => [
        const AddTransactionSubmitting(),
        const AddTransactionSuccess(42),
      ],
      verify: (_) {
        expect(repository.saveCallCount, 1);
        expect(useCase.calls, 1);
        expect(repository.savedTransaction, _entity());
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit validation failure emits [Submitting, Failure] without saving',
      build: buildCubit,
      act: (cubit) => cubit.submit(sampleAddTransactionInput(amountText: '0')),
      expect: () => [
        const AddTransactionSubmitting(),
        isA<AddTransactionFailure>().having(
          (s) => s.failure,
          'failure',
          isA<ValidationFailure>().having(
            (f) => f.code,
            'code',
            ValidationCode.amountNotPositive,
          ),
        ),
      ],
      verify: (_) {
        expect(repository.saveCallCount, 0);
        expect(useCase.calls, 1);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit database failure emits [Submitting, Failure] with the failure',
      build: buildCubit,
      act: (cubit) async {
        repository.saveResult = const Failed(DatabaseFailure('disk full'));
        await cubit.submit(sampleAddTransactionInput());
      },
      expect: () => [
        const AddTransactionSubmitting(),
        isA<AddTransactionFailure>().having(
          (s) => s.failure,
          'failure',
          isA<DatabaseFailure>(),
        ),
      ],
      verify: (_) {
        expect(repository.saveCallCount, 1);
      },
    );

    test('initial state is AddTransactionEditing', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.state, const AddTransactionEditing());
    });

    test('re-entrant submit is ignored while a save is in flight', () async {
      final completer = Completer<Result<int>>();
      repository.pendingSave = completer;
      final cubit = buildCubit();
      addTearDown(cubit.close);
      final states = <AddTransactionState>[];
      final sub = cubit.stream.listen(states.add);
      addTearDown(sub.cancel);

      final first = cubit.submit(sampleAddTransactionInput());
      await _flush();
      await cubit.submit(sampleAddTransactionInput());
      expect(repository.saveCallCount, 1);
      expect(cubit.state, const AddTransactionSubmitting());

      completer.complete(const Success(5));
      await first;
      await _flush();

      expect(repository.saveCallCount, 1);
      expect(states, const [
        AddTransactionSubmitting(),
        AddTransactionSuccess(5),
      ]);
    });

    test(
      'does not emit success after close while a save is in flight',
      () async {
        final completer = Completer<Result<int>>();
        repository.pendingSave = completer;
        final cubit = buildCubit();
        final states = <AddTransactionState>[];
        final sub = cubit.stream.listen(states.add);
        addTearDown(sub.cancel);

        final future = cubit.submit(sampleAddTransactionInput());
        await _flush();
        await cubit.close();
        completer.complete(const Success(7));
        await future;
        await _flush();

        expect(states, const [AddTransactionSubmitting()]);
      },
    );
  });
}

TransactionEntity _entity({int amountMinor = 12345}) {
  return TransactionEntity(
    amountMinor: amountMinor,
    currencyCode: 'EGP',
    description: 'Lunch',
    category: '🍔 Food & Drinks',
    type: TransactionType.expense,
    date: DateTime(2026, 8, 25),
  );
}
