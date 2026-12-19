import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'amount_input_formatter.dart';
import 'inline_error.dart';

/// Amount text field with the active currency suffix and inline validation.
class TransactionAmountField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TextField(
      key: const ValueKey('add-transaction-amount'),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [AmountInputFormatter()],
      textInputAction: TextInputAction.next,
      style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
      decoration: InputDecoration(
        labelText: l10n.amount,
        suffixText: currencyCode,
        error: error == null ? null : InlineError(message: error!),
      ),
    );
  }
}
