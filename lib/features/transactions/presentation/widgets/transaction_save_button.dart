import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Submit button that disables and shows a spinner while saving.
class TransactionSaveButton extends StatelessWidget {
  final bool submitting;
  final VoidCallback onPressed;

  const TransactionSaveButton({
    super.key,
    required this.submitting,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return FilledButton(
      key: const ValueKey('add-transaction-save'),
      onPressed: submitting ? null : onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      child: submitting
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Text(l10n.save),
              ],
            )
          : Text(l10n.save),
    );
  }
}
