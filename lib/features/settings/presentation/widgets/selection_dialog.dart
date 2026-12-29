import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// One selectable value in a [SelectionDialog].
class Option<T> {
  final String key;
  final String label;
  final T value;

  const Option({required this.key, required this.label, required this.value});
}

/// Dialog listing [options] and popping the selected value, or null on cancel.
class SelectionDialog<T> extends StatelessWidget {
  final String title;
  final List<Option<T>> options;
  final T selected;

  const SelectionDialog({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in options)
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey(option.key),
                  onTap: () => Navigator.of(context).pop(option.value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: option.value == selected
                                    ? scheme.primary
                                    : scheme.onSurface,
                                fontWeight: option.value == selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (option.value == selected) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check, size: 20, color: scheme.primary),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('settings-dialog-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
