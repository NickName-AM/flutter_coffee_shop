import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/auth_seed.dart';

/// Run this twice. First run seeds an order; second run must find it at
/// launch, proving state survives a full app relaunch on the device.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('state survives relaunch', (tester) async {
    // The AuthGate would otherwise open on the welcome screen.
    await seedSignedInSession();
    await app.main();
    await tester.pumpAndSettle();

    // Go to profile and check for existing history.
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    if (find.textContaining('No orders yet').evaluate().isNotEmpty) {
      debugPrint('PERSISTENCE_CHECK: no orders yet — seeding one');
      // Back home, add first coffee to cart, checkout.
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Strawberry Frappuccino'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      // Real-time wait for the notice to expire.
      await Future<void>.delayed(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Pay '));
      await tester.pumpAndSettle();
      expect(find.text('Order confirmed'), findsOneWidget);
      debugPrint('PERSISTENCE_CHECK: SEEDED');
    } else {
      expect(find.textContaining('1x Strawberry Frappuccino'), findsWidgets);
      debugPrint('PERSISTENCE_CHECK: FOUND_EXISTING — persistence works');
    }
  });
}
