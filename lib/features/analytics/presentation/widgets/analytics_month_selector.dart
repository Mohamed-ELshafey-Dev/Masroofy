import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../utils/analytics_month_label.dart';

/// Month selector with previous/next controls and a Western-digit month label.
class AnalyticsMonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final DateTime currentMonth;
  final ValueChanged<DateTime> onMonthSelected;

  const AnalyticsMonthSelector({
    super.key,
    required this.selectedMonth,
    required this.currentMonth,
    required this.onMonthSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.colorTokens;
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final selected = DateTime(selectedMonth.year, selectedMonth.month);
    final current = DateTime(currentMonth.year, currentMonth.month);
    final canGoNext = selected.isBefore(current);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final previous = DateTime(selected.year, selected.month - 1);
    final next = DateTime(selected.year, selected.month + 1);

    Widget button({
      required Key key,
      required IconData icon,
      required String tooltip,
      required VoidCallback? onPressed,
    }) {
      return IconButton(
        key: key,
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: 24,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(44),
          maximumSize: const Size.square(44),
          foregroundColor: tokens.primaryOnDark,
          disabledForegroundColor: tokens.bodyMuted.withValues(alpha: 0.4),
        ),
      );
    }

    return Row(
      children: [
        button(
          key: const ValueKey('analytics-previous-month'),
          icon: isRtl ? Icons.chevron_right : Icons.chevron_left,
          tooltip: l10n.previousMonth,
          onPressed: () => onMonthSelected(previous),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                analyticsMonthLabel(selected, localeName),
                key: const ValueKey('analytics-month-label'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: tokens.onDark,
                ),
              ),
            ),
          ),
        ),
        button(
          key: const ValueKey('analytics-next-month'),
          icon: isRtl ? Icons.chevron_left : Icons.chevron_right,
          tooltip: l10n.nextMonth,
          onPressed: canGoNext ? () => onMonthSelected(next) : null,
        ),
      ],
    );
  }
}
