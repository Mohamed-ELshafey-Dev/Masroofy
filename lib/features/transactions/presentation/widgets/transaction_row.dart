import 'package:flutter/material.dart';

import '../../../../core/localization/category_localizer.dart';
import '../../../../core/utils/money_parser.dart';
import '../../../../core/utils/transaction_type.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';

/// Reusable transaction list row: type icon + label/subtitle + signed amount.
///
/// Income/expense are distinguished by sign, label, and icon, never by color.
class TransactionRow extends StatelessWidget {
  final TransactionEntity transaction;

  /// Optional trailing control (e.g. the overflow menu on Transactions).
  final Widget? trailing;

  const TransactionRow({super.key, required this.transaction, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final category = localizeCategory(transaction.category, languageCode);
    final description = transaction.description?.trim();
    final title = (description == null || description.isEmpty)
        ? category
        : description;
    final dateText = MoneyParser.normalize(
      MaterialLocalizations.of(context).formatMediumDate(transaction.date),
    );
    final isIncome = transaction.type == TransactionType.income;
    final signedMinor = isIncome
        ? transaction.amountMinor
        : -transaction.amountMinor;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final amount = MoneyText(
              signedMinor,
              transaction.currencyCode,
              showSign: true,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
              ),
            );
            // Cap the amount at a share of the row and scale it down only when
            // it would not fit, so long amounts and narrow/RTL layouts never
            // overflow.
            final amountWidget = constraints.maxWidth.isFinite
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.45,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: amount,
                    ),
                  )
                : amount;
            return Row(
              children: [
                Icon(
                  isIncome
                      ? Icons.add_circle_outline
                      : Icons.remove_circle_outline,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: isIncome ? l10n.income : l10n.expense,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$category · $dateText',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                amountWidget,
                if (trailing != null) ...[const SizedBox(width: 4), trailing!],
              ],
            );
          },
        ),
      ),
    );
  }
}
