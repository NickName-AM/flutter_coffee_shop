import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/auth_seed.dart';

/// Drives the store picker and rewards flows:
/// checkout → edit store → switch store → confirm, then profile → rewards →
/// scan sheet.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('drive store picker and rewards', (tester) async {
    // The AuthGate would otherwise open on the welcome screen.
    await seedSignedInSession();
    await app.main();
    await tester.pumpAndSettle();
    Future<void> pause() => Future<void>.delayed(const Duration(seconds: 3));

    // Quick-add from the grid, go to checkout.
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    // Store picker.
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Order ahead'), findsOneWidget);
    await pause();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('Kaffe Old Town'), findsWidgets);
    await pause();
    await tester.tap(find.text('Confirm store'));
    await tester.pumpAndSettle();
    expect(find.text('Pickup · Kaffe Old Town'), findsOneWidget);
    await pause();

    // Back out to the tabs, open rewards from profile.
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaffe Rewards'));
    await tester.pumpAndSettle();
    expect(find.text('Redeem your stars'), findsOneWidget);
    await pause();

    // Scan sheet.
    await tester.tap(find.text('Scan in store'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Show this code'), findsOneWidget);
    await pause();
  });
}
