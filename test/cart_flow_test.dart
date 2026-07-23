import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/cart_page.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('checkout places an order and empties the cart', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: CartPage())),
      ),
    );

    // Seed the cart: espresso L (8.00) x2 = 16.00.
    container.read(cartProvider.notifier).add('esp_single', CoffeeSize.l, 2);
    await tester.pumpAndSettle();

    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text(r'$16.00'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    // Full checkout page: subtotal 16.00 + 8.5% tax + default 15% tip.
    expect(find.text(r'Pay $19.76'), findsOneWidget);
    await tester.tap(find.textContaining('Pay '));
    await tester.pumpAndSettle();

    expect(find.text('Order confirmed'), findsOneWidget);
    expect(container.read(cartProvider), isEmpty);

    // Order landed in history and survived via prefs.
    expect(prefs.getString('orders_v1'), isNotNull);
    expect(prefs.getString('orders_v1'), contains('Espresso'));
  });
}
