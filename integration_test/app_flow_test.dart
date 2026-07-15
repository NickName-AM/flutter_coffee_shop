import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Drives the full user journey on a real device/simulator:
/// search → filter → detail → add to cart → checkout → order in profile.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full order journey', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    Future<void> pause() => Future<void>.delayed(const Duration(seconds: 2));

    // Home renders the menu.
    expect(find.text('Strawberry Frappuccino'), findsOneWidget);
    await pause();

    // Search narrows the list.
    await tester.enterText(find.byType(TextField), 'cara');
    await tester.pumpAndSettle();
    expect(find.text('Caramel Frappuccino'), findsOneWidget);
    expect(find.text('Strawberry Frappuccino'), findsNothing);
    await pause();

    // Clear search, filter by the Cappuccino chip.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cappuccino'));
    await tester.pumpAndSettle();
    expect(find.text('Classic Cappuccino'), findsOneWidget);
    expect(find.text('Strawberry Frappuccino'), findsNothing);
    await pause();

    // Favorite the first visible card (Caramel Cappuccino).
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    // Open detail, pick XL, quantity 2, add to cart.
    await tester.tap(find.text('Caramel Cappuccino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('XL'));
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    // 17.00 * 1.2 * 2
    expect(find.text(r'$40.80'), findsOneWidget);
    await pause();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    // Real-time wait for the confirmation SnackBar to expire.
    await Future<void>.delayed(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Go to cart tab (3rd icon), checkout.
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Caramel Cappuccino'), findsOneWidget);
    await pause();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    await pause();
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Order placed!'), findsOneWidget);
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
    expect(find.text(r'$40.80'), findsOneWidget);
    await pause();
  });
}
