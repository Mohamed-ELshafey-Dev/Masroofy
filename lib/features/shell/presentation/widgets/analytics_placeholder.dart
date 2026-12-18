import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'placeholder_scaffold.dart';

/// Placeholder destination for the not-yet-built Analytics tab.
class AnalyticsPlaceholder extends StatelessWidget {
  const AnalyticsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScaffold(title: AppLocalizations.of(context)!.analytics);
  }
}
