import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/widgets/money_text.dart';
import 'package:masroofy/l10n/app_localizations.dart';

void main() {
  testWidgets('MoneyText keeps LTR order in Arabic locale', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: MoneyText(123450, 'EGP', showSign: true),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('+1,234.50 EGP'));
    expect(text.textDirection, TextDirection.ltr);
  });
}
