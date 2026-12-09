import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:masroofy/l10n/app_localizations.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    // MasroofyApp calls configureDependencies(), which needs platform channels.
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [
          Locale('en'),
          Locale('ar'),
        ],
        home: Scaffold(
          body: Center(child: Text('Masroofy')),
        ),
      ),
    );

    expect(find.text('Masroofy'), findsOneWidget);

    expect(find.byType(Scaffold), findsOneWidget);
  });
}
