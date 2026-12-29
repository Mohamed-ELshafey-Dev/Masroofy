import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';

/// One category row: tint dot, localized name, amount, and percentage.
class CategoryBreakdownRow extends StatelessWidget {
  final String name;
  final int amountMinor;
  final int percent;
  final Color color;
  final String currencyCode;

  const CategoryBreakdownRow({
    super.key,
    required this.name,
    required this.amountMinor,
    required this.percent,
    required this.color,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final amount = MoneyFormatter.format(amountMinor, currencyCode);

    return Semantics(
      label: l10n.categoryShareSemantics(name, amount, percent),
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Text(
                    name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: MoneyText(
                          amountMinor,
                          currencyCode,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.percentLabel(percent),
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
