import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/home/home_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpHome(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: Scaffold(body: HomePage())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping a category chip filters the list', (tester) async {
    await pumpHome(tester);

    expect(find.text('Strawberry Frappuccino'), findsOneWidget);

    await tester.tap(find.text('Espresso'));
    await tester.pumpAndSettle();

    expect(find.text('Strawberry Frappuccino'), findsNothing);
    expect(find.text('Espresso Macchiato'), findsOneWidget);
  });

  testWidgets('typing in search filters the list', (tester) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), 'strawberry');
    await tester.pumpAndSettle();

    expect(find.text('Strawberry Frappuccino'), findsOneWidget);
    expect(find.text('Caramel Frappuccino'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz nothing');
    await tester.pumpAndSettle();
    expect(find.text('No coffee found'), findsOneWidget);
  });
}
