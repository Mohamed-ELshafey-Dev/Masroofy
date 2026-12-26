import 'package:flutter/material.dart';

import '../../../../core/localization/category_localizer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';
import '../utils/analytics_category_tint.dart';
import '../utils/analytics_percent.dart';
import 'analytics_section_message.dart';
import 'category_breakdown_row.dart';
import 'category_donut_chart.dart';

/// Parchment section with the category donut and one row for every category.
class CategoryBreakdownSection extends StatelessWidget {
  final AnalyticsSummary summary;

  const CategoryBreakdownSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final categories = summary.categoryTotals;
    final totalMinor = categories.fold<int>(
      0,
      (sum, category) => sum + category.amountMinor,
    );
    final hasData = categories.isNotEmpty && totalMinor > 0;

    return ColoredBox(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.byCategory,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            if (!hasData)
              AnalyticsSectionMessage(message: l10n.categoryBreakdownEmpty)
            else ...[
              Center(
                child: CategoryDonutChart(
                  summary: summary,
                  totalMinor: totalMinor,
                ),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < categories.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                CategoryBreakdownRow(
                  key: ValueKey('analytics-category-row-$i'),
                  name: localizeCategory(categories[i].category, languageCode),
                  amountMinor: categories[i].amountMinor,
                  percent: analyticsPercent(
                    categories[i].amountMinor,
                    totalMinor,
                  ),
                  color: analyticsCategoryTint(
                    primary: scheme.primary,
                    onSurface: scheme.onSurface,
                    index: i,
                  ),
                  currencyCode: summary.currencyCode,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
