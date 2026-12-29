import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Dashboard empty state with an entry point to add the first transaction.
class EmptyDashboard extends StatelessWidget {
  final VoidCallback onAdd;

  const EmptyDashboard({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noTransactions,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('dashboard-add-transaction'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.addTransaction),
            ),
          ],
        ),
      ),
    );
  }
}
