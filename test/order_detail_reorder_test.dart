import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/orders/order_detail_page.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Order _order(List<OrderLine> lines) => Order(
  id: 'ORD-1000',
  placedAt: DateTime(2026, 3, 4, 9, 15),
  lines: lines,
  subtotal: 16,
  tax: 1.36,
  tip: 2.4,
  total: 19.76,
  storeName: 'Kaffe Riverside',
  starsEarned: 16,
);

void main() {
  late ProviderContainer container;

  Future<void> pumpDetail(WidgetTester tester, Order order) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: OrderDetailPage(order: order)),
      ),
    );
    // Let the menu FutureProvider resolve before interacting.
    await tester.pumpAndSettle();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    // Warm the menu so valueOrNull is populated by the time Reorder is tapped.
    await container.read(menuProvider.future);
  });

  testWidgets('reorder puts the order lines back into the cart', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      _order(const [
        OrderLine(
          coffeeName: 'Espresso',
          size: CoffeeSize.l,
          quantity: 2,
          unitPrice: 8,
        ),
      ]),
    );

    // Receipt rendered.
    expect(find.text('ORD-1000'), findsOneWidget);
    expect(find.text('Kaffe Riverside'), findsOneWidget);
    expect(find.text('Espresso (L)'), findsOneWidget);
    expect(find.text(r'$19.76'), findsOneWidget);
    expect(find.text('16 ★ earned on this order'), findsOneWidget);

    expect(container.read(cartProvider), isEmpty);

    await tester.tap(find.text('Reorder'));
    await tester.pumpAndSettle();

    final cart = container.read(cartProvider);
    expect(cart, hasLength(1));
    expect(cart.single.coffeeId, 'esp_single');
    expect(cart.single.size, CoffeeSize.l);
    expect(cart.single.quantity, 2);
    expect(find.text('Added 1 item back to your cart'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('reorder skips lines whose coffee left the menu', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      _order(const [
        OrderLine(
          coffeeName: 'Espresso',
          size: CoffeeSize.m,
          quantity: 1,
          unitPrice: 6.4,
        ),
        OrderLine(
          coffeeName: 'Pumpkin Spice Latte',
          size: CoffeeSize.l,
          quantity: 1,
          unitPrice: 7,
        ),
      ]),
    );

    await tester.tap(find.text('Reorder'));
    await tester.pumpAndSettle();

    expect(container.read(cartProvider), hasLength(1));
    expect(
      find.textContaining('1 item is off the menu'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('reorder leaves the cart alone when nothing still exists', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      _order(const [
        OrderLine(
          coffeeName: 'Pumpkin Spice Latte',
          size: CoffeeSize.l,
          quantity: 1,
          unitPrice: 7,
        ),
      ]),
    );

    await tester.tap(find.text('Reorder'));
    await tester.pumpAndSettle();

    expect(container.read(cartProvider), isEmpty);
    expect(
      find.textContaining('no longer on the menu'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
