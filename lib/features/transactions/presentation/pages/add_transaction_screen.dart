import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../cubit/add_transaction_cubit.dart';
import '../cubit/add_transaction_input.dart';
import '../widgets/add_transaction_form_body.dart';
import '../widgets/add_transaction_success_listener.dart';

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
    final input = AddTransactionInput(
      amountText: _amountController.text,
      currencyCode: _activeCurrencyCode(context),
      description: _descriptionController.text,
      category: _category,
      type: _type,
      date: _date,
    );
    await _cubit.submit(input);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = switch (context.watch<SettingsCubit>().state) {
      SettingsReady(:final currencyCode) => currencyCode,
    };
    return BlocProvider.value(
      value: _cubit,
      child: AddTransactionSuccessListener(
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.addTransaction)),
          body: SafeArea(
            child: AddTransactionFormBody(
              amountController: _amountController,
              descriptionController: _descriptionController,
              currencyCode: currencyCode,
              selectedType: _type,
              selectedCategory: _category,
              date: _date,
              onTypeChanged: (type) => setState(() => _type = type),
              onCategoryChanged: (category) =>
                  setState(() => _category = category),
              onDateTap: _pickDate,
              onSubmit: _submit,
            ),
          ),
        ),
      ),
    );
  }
}
