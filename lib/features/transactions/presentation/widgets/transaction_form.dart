import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_parser.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../l10n/app_localizations.dart';
import 'inline_error.dart';
import 'section_label.dart';
import 'transaction_amount_field.dart';
import 'transaction_category_selector.dart';
import 'transaction_date_field.dart';
import 'transaction_save_button.dart';
import 'transaction_type_selector.dart';

/// Manual transaction entry form assembled from section widgets.
class TransactionForm extends StatelessWidget {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final String currencyCode;
  final TransactionType selectedType;
  final String selectedCategory;
  final DateTime date;
  final String? amountError;
  final String? formError;
  final bool submitting;
  final ValueChanged<TransactionType> onTypeChanged;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onDateTap;
  final VoidCallback onSubmit;

  const TransactionForm({
    super.key,
    required this.amountController,
    required this.descriptionController,
    required this.currencyCode,
    required this.selectedType,
    required this.selectedCategory,
    required this.date,
    required this.amountError,
    required this.formError,
    required this.submitting,
    required this.onTypeChanged,
    required this.onCategoryChanged,
    required this.onDateTap,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final dateText = MoneyParser.normalize(
      MaterialLocalizations.of(context).formatMediumDate(date),
    );

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TransactionAmountField(
            controller: amountController,
            currencyCode: currencyCode,
            error: amountError,
          ),
          const SizedBox(height: 20),
          SectionLabel(label: l10n.type),
          const SizedBox(height: 8),
          TransactionTypeSelector(
            selectedType: selectedType,
            onChanged: onTypeChanged,
          ),
          const SizedBox(height: 20),
          SectionLabel(label: l10n.category),
          const SizedBox(height: 8),
          TransactionCategorySelector(
            selectedCategory: selectedCategory,
            onSelected: onCategoryChanged,
          ),
          const SizedBox(height: 20),
          TransactionDateField(dateText: dateText, onTap: onDateTap),
          const SizedBox(height: 20),
          TextField(
            key: const ValueKey('add-transaction-description'),
            controller: descriptionController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(labelText: l10n.description),
          ),
          if (formError != null) ...[
            const SizedBox(height: 16),
            InlineError(
              key: const ValueKey('add-transaction-error'),
              message: formError!,
            ),
          ],
          const SizedBox(height: 24),
          TransactionSaveButton(submitting: submitting, onPressed: onSubmit),
        ],
      ),
    );
  }
}
