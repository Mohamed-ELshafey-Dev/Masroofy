import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/localization/category_localizer.dart';
import '../../../../core/localization/failure_localizer.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/money_parser.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../core/widgets/app_choice_chip.dart';
import '../../../../injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../domain/entities/transaction_entity.dart';
import '../cubit/add_transaction_cubit.dart';
import '../cubit/add_transaction_state.dart';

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
    final amountMinor =
        MoneyParser.parseToMinor(_amountController.text, currencyCode) ?? 0;
    final trimmedDescription = _descriptionController.text.trim();
    final transaction = TransactionEntity(
      amountMinor: amountMinor,
      currencyCode: currencyCode,
      description: trimmedDescription.isEmpty ? null : trimmedDescription,
      category: _category,
      type: _type,
      date: _date,
    );
    await _cubit.submit(transaction);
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
          messenger.showSnackBar(
            SnackBar(content: Text(loc.transactionSaved)),
          );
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
                return _buildForm(
                  context,
                  currencyCode: currencyCode,
                  failure: failure,
                  submitting: submitting,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required String currencyCode,
    required Failure? failure,
    required bool submitting,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final amountError = failure is ValidationFailure &&
            failure.code == ValidationCode.amountNotPositive
        ? failure.localized(l10n)
        : null;
    final formError = failure != null && amountError == null
        ? failure.localized(l10n)
        : null;
    final dateText = MoneyParser.normalize(
      MaterialLocalizations.of(context).formatMediumDate(_date),
    );

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('add-transaction-amount'),
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(
              labelText: l10n.amount,
              suffixText: currencyCode,
              error: amountError == null
                  ? null
                  : _InlineError(message: amountError),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: l10n.type),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppChoiceChip(
                key: const ValueKey('add-type-expense'),
                label: l10n.expense,
                selected: _type == TransactionType.expense,
                onTap: () => setState(() => _type = TransactionType.expense),
              ),
              AppChoiceChip(
                key: const ValueKey('add-type-income'),
                label: l10n.income,
                selected: _type == TransactionType.income,
                onTap: () => setState(() => _type = TransactionType.income),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: l10n.category),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < AppConstants.defaultCategories.length; i++)
                AppChoiceChip(
                  key: ValueKey('add-category-$i'),
                  label: localizeCategory(
                    AppConstants.defaultCategories[i],
                    languageCode,
                  ),
                  selected: _category == AppConstants.defaultCategories[i],
                  onTap: () => setState(() {
                    _category = AppConstants.defaultCategories[i];
                  }),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Material(
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('add-transaction-date'),
              onTap: _pickDate,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.date,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dateText,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.expand_more,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            key: const ValueKey('add-transaction-description'),
            controller: _descriptionController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(labelText: l10n.description),
          ),
          if (formError != null) ...[
            const SizedBox(height: 16),
            _InlineError(
              key: const ValueKey('add-transaction-error'),
              message: formError,
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            key: const ValueKey('add-transaction-save'),
            onPressed: submitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: submitting
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(l10n.save),
                    ],
                  )
                : Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;

  const _InlineError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline, size: 18, color: scheme.error),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
          ),
        ),
      ],
    );
  }
}
