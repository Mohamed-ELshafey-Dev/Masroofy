import 'package:material_ui/material_ui.dart';

import '../utils/money_formatter.dart';

/// Displays a formatted money amount forced to LTR so sign, digits, and the
/// currency code keep their order inside Arabic (RTL) layouts.
class MoneyText extends StatelessWidget {
  final int amountMinor;
  final String currencyCode;
  final bool showSign;
  final TextStyle? style;

  const MoneyText(
    this.amountMinor,
    this.currencyCode, {
    super.key,
    this.showSign = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      MoneyFormatter.format(amountMinor, currencyCode, showSign: showSign),
      textDirection: TextDirection.ltr,
      style: style,
    );
  }
}
