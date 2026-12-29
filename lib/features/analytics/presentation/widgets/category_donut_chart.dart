import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/category_localizer.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/analytics_summary.dart';
import '../utils/analytics_category_tint.dart';
import '../utils/analytics_percent.dart';

/// Donut chart of selected-month expenses by category with total in the center.
class CategoryDonutChart extends StatelessWidget {
  final AnalyticsSummary summary;
  final int totalMinor;

  const CategoryDonutChart({
    super.key,
    required this.summary,
    required this.totalMinor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final categories = summary.categoryTotals;
    final shares = categories
        .map((category) {
          final name = localizeCategory(category.category, languageCode);
          final amount = MoneyFormatter.format(
            category.amountMinor,
            summary.currencyCode,
          );
          final percent = analyticsPercent(category.amountMinor, totalMinor);
          return l10n.categoryShareSemantics(name, amount, percent);
        })
        .join(', ');
    final semanticsLabel = l10n.spendingDonutSemantics(
      MoneyFormatter.format(totalMinor, summary.currencyCode),
      shares,
    );

    return Semantics(
      key: const ValueKey('analytics-donut'),
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 164,
                height: 164,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outlineVariant, width: 24),
                ),
              ),
              PieChart(
                PieChartData(
                  centerSpaceRadius: 58,
                  sectionsSpace: 2,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: [
                    for (var i = 0; i < categories.length; i++)
                      PieChartSectionData(
                        value: categories[i].amountMinor.toDouble(),
                        color: analyticsCategoryTint(
                          primary: scheme.primary,
                          surface: scheme.surfaceContainerHigh,
                          index: i,
                        ),
                        radius: 24,
                        showTitle: false,
                      ),
                  ],
                ),
                duration: Duration.zero,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.totalSpending,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MoneyText(
                        totalMinor,
                        summary.currencyCode,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
