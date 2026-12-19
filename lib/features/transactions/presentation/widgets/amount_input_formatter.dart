import 'package:flutter/services.dart';

/// Allows only digits (Western, Arabic-Indic, Eastern) and `.`, `,`, `٫`.
class AmountInputFormatter extends TextInputFormatter {
  static final RegExp _allowed = RegExp(r'^[0-9٠-٩۰-۹.,٫]*$');

  const AmountInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _allowed.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
