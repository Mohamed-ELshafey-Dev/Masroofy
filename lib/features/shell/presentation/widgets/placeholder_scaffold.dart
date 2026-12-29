import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Scaffold for not-yet-built destinations showing a coming-soon message.
class PlaceholderScaffold extends StatelessWidget {
  final String title;

  const PlaceholderScaffold({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          l10n.comingSoon,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
