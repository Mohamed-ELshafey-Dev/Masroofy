import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/features/transactions/presentation/widgets/amount_input_formatter.dart';

void main() {
  TextEditingValue value(String text, {int? offset}) {
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset ?? text.length),
    );
  }

  testWidgets('rejects "50 EGP" and keeps the old value with one callback', (
    tester,
  ) async {
    final rejected = <int>[];
    final formatter = AmountInputFormatter(
      onRejected: () => rejected.add(1),
    );
    final oldValue = value('50');
    final newValue = value('50 EGP');

    final result = formatter.formatEditUpdate(oldValue, newValue);

    expect(result, oldValue);
    expect(rejected, isEmpty);
    tester.binding.scheduleFrame();
    await tester.pump();
    expect(rejected, [1]);
  });

  testWidgets('strips spaces while accepting "1 234.50"', (tester) async {
    final rejected = <int>[];
    final formatter = AmountInputFormatter(
      onRejected: () => rejected.add(1),
    );
    final newValue = value('1 234.50');

    final result = formatter.formatEditUpdate(value(''), newValue);

    expect(result.text, '1234.50');
    expect(result.selection, const TextSelection.collapsed(offset: 7));
    expect(rejected, isEmpty);
  });

  testWidgets('strips bidi marks while accepting "\\u200E50\\u200F"', (
    tester,
  ) async {
    final rejected = <int>[];
    final formatter = AmountInputFormatter(
      onRejected: () => rejected.add(1),
    );

    final result = formatter.formatEditUpdate(
      value(''),
      value('\u200E50\u200F'),
    );

    expect(result.text, '50');
    expect(result.selection, const TextSelection.collapsed(offset: 2));
    expect(rejected, isEmpty);
  });

  testWidgets('preserves Arabic digits, Arabic separator, and comma', (
    tester,
  ) async {
    final formatter = AmountInputFormatter();
    final arabic = value('٣٫٥٠');
    final comma = value('1,5');

    expect(formatter.formatEditUpdate(value(''), arabic), arabic);
    expect(formatter.formatEditUpdate(value(''), comma), comma);
  });

  testWidgets('rejects "12abc" and keeps the old value with one callback', (
    tester,
  ) async {
    final rejected = <int>[];
    final formatter = AmountInputFormatter(
      onRejected: () => rejected.add(1),
    );
    final oldValue = value('12');

    final result = formatter.formatEditUpdate(oldValue, value('12abc'));

    expect(result, oldValue);
    tester.binding.scheduleFrame();
    await tester.pump();
    expect(rejected, [1]);
  });

  testWidgets('recomputes a valid selection offset after stripping', (
    tester,
  ) async {
    final formatter = AmountInputFormatter();

    final result = formatter.formatEditUpdate(
      value(''),
      value('12 34', offset: 3),
    );

    expect(result.text, '1234');
    expect(result.selection, const TextSelection.collapsed(offset: 2));
  });

  testWidgets('accepts an empty string', (tester) async {
    final formatter = AmountInputFormatter();
    final empty = value('');

    final result = formatter.formatEditUpdate(value('12'), empty);

    expect(result, empty);
  });
}
