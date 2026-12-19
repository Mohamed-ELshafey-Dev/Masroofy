import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Allows only digits (Western, Arabic-Indic, Eastern) and `.`, `,`, `٫`,
/// while silently stripping whitespace and invisible formatting characters.
class AmountInputFormatter extends TextInputFormatter {
  static final RegExp _allowed = RegExp(r'^[0-9٠-٩۰-۹.,٫]*$');
  static final RegExp _stripped = RegExp(
    r'[\s\u00A0\u200E\u200F\u061C\u202A-\u202E\u2066-\u2069]',
  );

  final VoidCallback? onRejected;

  AmountInputFormatter({this.onRejected});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = newValue.text.replaceAll(_stripped, '');
    if (!_allowed.hasMatch(cleaned)) {
      final callback = onRejected;
      if (callback != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => callback());
      }
      return oldValue;
    }
    if (cleaned == newValue.text) return newValue;
    return newValue.copyWith(
      text: cleaned,
      selection: TextSelection(
        baseOffset: _mapOffset(
          newValue.text,
          newValue.selection.baseOffset,
          cleaned.length,
        ),
        extentOffset: _mapOffset(
          newValue.text,
          newValue.selection.extentOffset,
          cleaned.length,
        ),
      ),
      composing: TextRange.empty,
    );
  }

  int _mapOffset(String original, int offset, int cleanedLength) {
    if (offset < 0) return cleanedLength;
    final prefix = original.substring(0, offset.clamp(0, original.length));
    final cleanedPrefix = prefix.replaceAll(_stripped, '');
    return cleanedPrefix.length.clamp(0, cleanedLength);
  }
}
