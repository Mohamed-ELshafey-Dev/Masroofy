import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/core/error/result.dart';
import 'package:masroofy/core/utils/transaction_type.dart';
import 'package:masroofy/features/transactions/domain/entities/transaction_entity.dart';
import 'package:masroofy/features/transactions/domain/usecases/add_transaction_usecase.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_state.dart';

import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
  });

  AddTransactionCubit buildCubit() =>
      AddTransactionCubit(AddTransactionUseCase(repository));

  group('AddTransactionCubit', () {
    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit success emits [Submitting, Success] with the saved id',
      build: buildCubit,
      act: (cubit) async {
        repository.saveResult = const Success(42);
        await cubit.submit(_entity());
      },
      expect: () => [
        const AddTransactionSubmitting(),
        const AddTransactionSuccess(42),
      ],
      verify: (_) {
        expect(repository.saveCallCount, 1);
        expect(repository.savedTransaction, _entity());
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit validation failure emits [Submitting, Failure] without saving',
      build: buildCubit,
      act: (cubit) async {
        await cubit.submit(_entity(amountMinor: 0));
      },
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
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit database failure emits [Submitting, Failure] with the failure',
      build: buildCubit,
      act: (cubit) async {
        repository.saveResult = const Failed(
          DatabaseFailure('disk full'),
        );
        await cubit.submit(_entity());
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
