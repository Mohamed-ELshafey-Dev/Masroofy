import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/transaction_type.dart';
import '../../../../core/widgets/app_choice_chip.dart';
import '../../../../l10n/app_localizations.dart';

/// Income/expense choice chips.
class TransactionTypeSelector extends StatelessWidget {
  final TransactionType selectedType;
  final ValueChanged<TransactionType> onChanged;

  const TransactionTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AppChoiceChip(
          key: const ValueKey('add-type-expense'),
          label: l10n.expense,
          selected: selectedType == TransactionType.expense,
          onTap: () => onChanged(TransactionType.expense),
        ),
        AppChoiceChip(
          key: const ValueKey('add-type-income'),
          label: l10n.income,
          selected: selectedType == TransactionType.income,
          onTap: () => onChanged(TransactionType.income),
        ),
      ],
    );
  }
}
