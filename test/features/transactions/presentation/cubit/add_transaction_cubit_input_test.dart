import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/error/failure.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_cubit.dart';
import 'package:masroofy/features/transactions/presentation/cubit/add_transaction_state.dart';

import '../../../../helpers/add_transaction_input_test_helpers.dart';
import '../../../../helpers/counting_add_transaction_usecase.dart';
import '../../../../helpers/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late CountingAddTransactionUseCase useCase;

  setUp(() {
    repository = FakeTransactionRepository();
    addTearDown(repository.dispose);
    useCase = CountingAddTransactionUseCase(repository);
  });

  AddTransactionCubit buildCubit() => AddTransactionCubit(useCase);

  Matcher amountInvalidFailure() => isA<AddTransactionFailure>().having(
    (state) => state.failure,
    'failure',
    isA<ValidationFailure>().having(
      (failure) => failure.code,
      'code',
      ValidationCode.amountInvalid,
    ),
  );

  group('AddTransactionCubit invalid amounts', () {
    final invalidCases = <(String, String)>[
      ('abc', 'EGP'),
      ('', 'EGP'),
      ('1.2345', 'EGP'),
      ('1,234', 'KWD'),
    ];
    for (final (amountText, currencyCode) in invalidCases) {
      blocTest<AddTransactionCubit, AddTransactionState>(
        'rejects "$amountText" on $currencyCode without Submitting or use case',
        build: buildCubit,
        act: (cubit) => cubit.submit(
          sampleAddTransactionInput(
            amountText: amountText,
            currencyCode: currencyCode,
          ),
        ),
        expect: () => [amountInvalidFailure()],
        verify: (_) {
          expect(useCase.calls, 0);
          expect(repository.saveCallCount, 0);
        },
      );
    }

    blocTest<AddTransactionCubit, AddTransactionState>(
      'two consecutive invalid submits emit two failure states',
      build: buildCubit,
      act: (cubit) async {
        await cubit.submit(sampleAddTransactionInput(amountText: 'abc'));
        await cubit.submit(sampleAddTransactionInput(amountText: 'abc'));
      },
      expect: () => [amountInvalidFailure(), amountInvalidFailure()],
      verify: (_) {
        expect(useCase.calls, 0);
        expect(repository.saveCallCount, 0);
      },
    );
  });

  group('AddTransactionCubit description handling', () {
    blocTest<AddTransactionCubit, AddTransactionState>(
      'stores whitespace-only description as null',
      build: buildCubit,
      act: (cubit) =>
          cubit.submit(sampleAddTransactionInput(description: '   ')),
      expect: () => [
        const AddTransactionSubmitting(),
        const AddTransactionSuccess(1),
      ],
      verify: (_) {
        expect(repository.savedTransaction!.description, isNull);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'trims non-empty description before saving',
      build: buildCubit,
      act: (cubit) =>
          cubit.submit(sampleAddTransactionInput(description: '  Coffee  ')),
      expect: () => [
        const AddTransactionSubmitting(),
        const AddTransactionSuccess(1),
      ],
      verify: (_) {
        expect(repository.savedTransaction!.description, 'Coffee');
      },
    );
  });
}
