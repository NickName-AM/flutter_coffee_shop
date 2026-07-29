import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/auth_seed.dart';

/// Drives the full user journey on a real device/simulator:
/// search → filter → customize → add to cart → checkout w/ promo → tracking.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full order journey', (tester) async {
    // The AuthGate would otherwise open on the welcome screen.
    await seedSignedInSession();
    await app.main();
    await tester.pumpAndSettle();
    Future<void> pause() => Future<void>.delayed(const Duration(seconds: 2));

    // Home renders the menu with the hero card.
    expect(find.text('Strawberry Frappuccino'), findsOneWidget);
    await pause();

    // Search narrows the list.
    await tester.enterText(find.byType(TextField), 'cara');
    await tester.pumpAndSettle();
    expect(find.text('Caramel Frappuccino'), findsOneWidget);
    expect(find.text('Strawberry Frappuccino'), findsNothing);
    await pause();

    // Clear search, filter by the Cappuccino chip. (Plain text would also
    // match the category label on grid cards, so target the Chip widget.)
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Chip, 'Cappuccino'));
    await tester.pumpAndSettle();
    expect(find.text('Classic Cappuccino'), findsOneWidget);
    expect(find.text('Strawberry Frappuccino'), findsNothing);
    await pause();

    // Favorite the hero card (Caramel Cappuccino).
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    // Open customize: pick XL and an extra espresso shot.
    await tester.tap(find.text('Caramel Cappuccino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('XL'));
    await tester.pumpAndSettle();
    // 17.00 * 1.2 — shown in the title row and the Add to Cart bar.
    expect(find.text(r'$20.40'), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text(r'$21.40'), findsNWidgets(2));
    await pause();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    // Real-time wait for the confirmation notice to expire.
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Go to cart tab, bump quantity to 2.
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Caramel Cappuccino'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    // 21.40 * 2 on the checkout bar.
    expect(find.text(r'$42.80'), findsOneWidget);
    await pause();

    // Checkout: store card, promo code, pay.
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Pickup · Kaffe Riverside'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'KAFFE10');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Promo (KAFFE10)'), findsOneWidget);
    // Real-time wait for the "Promo applied" notice to expire.
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pay '));
    await tester.pumpAndSettle();

    // Order tracking.
    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.textContaining('Ready by'), findsOneWidget);
    expect(find.textContaining('★ earned'), findsOneWidget);
    await pause();
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();

    // Favorites tab shows the hearted coffee.
    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Caramel Cappuccino'), findsOneWidget);
    await pause();

    // Profile tab shows the order in history.
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('2x Caramel Cappuccino'), findsOneWidget);
    await pause();
  });
}
