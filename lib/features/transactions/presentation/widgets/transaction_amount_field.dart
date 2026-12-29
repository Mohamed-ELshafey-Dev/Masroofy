import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'amount_input_formatter.dart';
import 'inline_error.dart';

/// Amount text field with the active currency suffix and inline validation.
class TransactionAmountField extends StatefulWidget {
  final TextEditingController controller;
  final String currencyCode;
  final String? error;

  const TransactionAmountField({
    super.key,
    required this.controller,
    required this.currencyCode,
    required this.error,
  });

  @override
  State<TransactionAmountField> createState() => _TransactionAmountFieldState();
}

class _TransactionAmountFieldState extends State<TransactionAmountField> {
  bool _rejected = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final error =
        widget.error ?? (_rejected ? l10n.validationAmountInvalid : null);
    return TextField(
      key: const ValueKey('add-transaction-amount'),
      controller: widget.controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        AmountInputFormatter(
          onRejected: () {
            if (!mounted) return;
            setState(() => _rejected = true);
          },
        ),
      ],
      onChanged: (_) {
        if (_rejected) setState(() => _rejected = false);
      },
      textInputAction: TextInputAction.next,
      style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
      decoration: InputDecoration(
        labelText: l10n.amount,
        suffixText: widget.currencyCode,
        error: error == null ? null : InlineError(message: error),
      ),
    );
  }
}
