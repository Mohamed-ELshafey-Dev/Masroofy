import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/money_parser.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/add_transaction_cubit.dart';
import '../cubit/add_transaction_state.dart';
import '../widgets/transaction_form.dart';

/// Manual transaction entry form opened from the shell's Quick Add tab.
class AddTransactionScreen extends StatefulWidget {
  /// Optional injected cubit (tests); when null the screen resolves it from DI.
  final AddTransactionCubit? cubit;

  const AddTransactionScreen({super.key, this.cubit});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late final AddTransactionCubit _cubit;
  late final bool _ownsCubit;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String _category = AppConstants.defaultCategories.first;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _ownsCubit = false;
      _cubit = widget.cubit!;
    } else {
      _ownsCubit = true;
      _cubit = getIt<AddTransactionCubit>();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _activeCurrencyCode(BuildContext context) {
    final settings = context.read<SettingsCubit>().state;
    return switch (settings) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _submit() async {
    final currencyCode = _activeCurrencyCode(context);
    final amountMinor = MoneyParser.parseToMinor(
      _amountController.text,
      currencyCode,
    );
    final trimmedDescription = _descriptionController.text.trim();
    final transaction = amountMinor == null
        ? null
        : TransactionEntity(
            amountMinor: amountMinor,
            currencyCode: currencyCode,
            description: trimmedDescription.isEmpty ? null : trimmedDescription,
            category: _category,
            type: _type,
            date: _date,
          );
    await _cubit.submit(transaction, amountMinor);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = switch (context.watch<SettingsCubit>().state) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<AddTransactionCubit, AddTransactionState>(
        listenWhen: (previous, current) =>
            current is AddTransactionSuccess &&
            previous is! AddTransactionSuccess,
        listener: (context, state) {
          final loc = AppLocalizations.of(context)!;
          final messenger = ScaffoldMessenger.of(context);
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(true);
          }
          messenger.showSnackBar(SnackBar(content: Text(loc.transactionSaved)));
        },
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.addTransaction)),
          body: SafeArea(
            child: BlocBuilder<AddTransactionCubit, AddTransactionState>(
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
                  amountController: _amountController,
                  descriptionController: _descriptionController,
                  currencyCode: currencyCode,
                  selectedType: _type,
                  selectedCategory: _category,
                  date: _date,
                  amountError: amountError,
                  formError: formError,
                  submitting: submitting,
                  onTypeChanged: (type) => setState(() => _type = type),
                  onCategoryChanged: (category) =>
                      setState(() => _category = category),
                  onDateTap: _pickDate,
                  onSubmit: _submit,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
