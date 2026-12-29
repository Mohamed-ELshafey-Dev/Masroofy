import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/transaction_type.dart';
import '../../../../core/widgets/app_choice_chip.dart';
import '../../../../l10n/app_localizations.dart';

/// Search field and type filter chips shown above the transactions list.
class TransactionFilterHeader extends StatelessWidget {
  final TextEditingController controller;
  final TransactionType? selectedType;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<TransactionType?> onSelectType;

  const TransactionFilterHeader({
    super.key,
    required this.controller,
    required this.selectedType,
    required this.onQueryChanged,
    required this.onSelectType,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    final focusedPillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: scheme.primary, width: 2),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
          child: TextField(
            key: const ValueKey('transactions-search'),
            controller: controller,
            textInputAction: TextInputAction.search,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: l10n.search,
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              isDense: true,
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              constraints: const BoxConstraints(minHeight: 44),
              filled: true,
              fillColor: scheme.surface,
              border: pillBorder,
              enabledBorder: pillBorder,
              focusedBorder: focusedPillBorder,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
          child: Row(
            children: [
              AppChoiceChip(
                key: const ValueKey('filter-all'),
                label: l10n.all,
                selected: selectedType == null,
                onTap: () => onSelectType(null),
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                key: const ValueKey('filter-income'),
                label: l10n.income,
                selected: selectedType == TransactionType.income,
                onTap: () => onSelectType(TransactionType.income),
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                key: const ValueKey('filter-expense'),
                label: l10n.expense,
                selected: selectedType == TransactionType.expense,
                onTap: () => onSelectType(TransactionType.expense),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
