import 'package:flutter/material.dart';

import '../../../../core/theme/app_color_tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Analytics title on the dark header tile.
class AnalyticsTitle extends StatelessWidget {
  const AnalyticsTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.colorTokens;
    return Text(
      AppLocalizations.of(context)!.analyticsTitle,
      key: const ValueKey('analytics-title'),
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineSmall?.copyWith(color: tokens.onDark),
    );
  }
}
