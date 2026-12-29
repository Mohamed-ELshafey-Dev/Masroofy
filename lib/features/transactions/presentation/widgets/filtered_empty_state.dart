import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Empty state when filters match no transactions, with a clear action.
class FilteredEmptyState extends StatelessWidget {
  final VoidCallback onClearFilters;

  const FilteredEmptyState({super.key, required this.onClearFilters});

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
            Icon(Icons.search_off, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              l10n.noFilterResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onClearFilters,
              child: Text(l10n.clearFilter),
            ),
          ],
        ),
      ),
    );
  }
}
