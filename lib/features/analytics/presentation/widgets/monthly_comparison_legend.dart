import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Legend for the monthly income and expense bars.
class MonthlyComparisonLegend extends StatelessWidget {
  final Color incomeColor;
  final Color expenseColor;

  const MonthlyComparisonLegend({
    super.key,
    required this.incomeColor,
    required this.expenseColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurface,
    );

    Widget item(Color color, String label, {bool outlined = false}) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: outlined
                    ? Border.all(color: scheme.outlineVariant)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: labelStyle),
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 24,
      runSpacing: 8,
      children: [
        item(incomeColor, l10n.monthlyIncome),
        item(expenseColor, l10n.expenses, outlined: true),
      ],
    );
  }
}
