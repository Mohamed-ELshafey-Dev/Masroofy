import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/add_transaction_cubit.dart';
import '../cubit/add_transaction_state.dart';
import 'transaction_form.dart';

/// Maps [AddTransactionCubit] state to inline errors and form props.
class AddTransactionFormBody extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final String currencyCode;
  final TransactionType selectedType;
  final String selectedCategory;
  final DateTime date;
  final ValueChanged<TransactionType> onTypeChanged;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onDateTap;
  final VoidCallback onSubmit;

  const AddTransactionFormBody({
    super.key,
    required this.amountController,
    required this.descriptionController,
    required this.currencyCode,
    required this.selectedType,
    required this.selectedCategory,
    required this.date,
    required this.onTypeChanged,
    required this.onCategoryChanged,
    required this.onDateTap,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AddTransactionCubit, AddTransactionState>(
      builder: (context, state) {
        final failure = switch (state) {
          AddTransactionFailure(:final failure) => failure,
          AddTransactionEditing() ||
          AddTransactionSubmitting() ||
          AddTransactionSuccess() => null,
        };
        final submitting = state is AddTransactionSubmitting;
        final amountError =
            failure is ValidationFailure &&
                (failure.code == ValidationCode.amountNotPositive ||
                    failure.code == ValidationCode.amountInvalid)
            ? failure.localized(l10n)
            : null;
        final formError = failure != null && amountError == null
            ? failure.localized(l10n)
            : null;
        return TransactionForm(
          amountController: amountController,
          descriptionController: descriptionController,
          currencyCode: currencyCode,
          selectedType: selectedType,
          selectedCategory: selectedCategory,
          date: date,
          amountError: amountError,
          formError: formError,
          submitting: submitting,
          onTypeChanged: onTypeChanged,
          onCategoryChanged: onCategoryChanged,
          onDateTap: onDateTap,
          onSubmit: onSubmit,
        );
      },
    );
  }
}
