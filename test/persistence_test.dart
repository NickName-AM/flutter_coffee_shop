import 'package:flutter_coffee_shop/data/cart_repository.dart';
import 'package:flutter_coffee_shop/data/order_repository.dart';
import 'package:flutter_coffee_shop/models/cart_item.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('CartItem JSON round-trip', () {
    const item = CartItem(
      coffeeId: 'frap_choco',
      size: CoffeeSize.xl,
      quantity: 3,
    );
    expect(CartItem.fromJson(item.toJson()), item);
  });

  test('Order JSON round-trip preserves lines and total', () {
    final order = Order(
      id: 'ORD-1',
      placedAt: DateTime(2026, 7, 14, 9, 30),
      lines: const [
        OrderLine(
          coffeeName: 'Espresso',
          size: CoffeeSize.s,
          quantity: 2,
          unitPrice: 4.8,
        ),
      ],
      total: 9.6,
    );

    final restored = Order.fromJson(order.toJson());
    expect(restored.id, order.id);
    expect(restored.placedAt, order.placedAt);
    expect(restored.total, order.total);
    expect(restored.lines, hasLength(1));
    expect(restored.lines.first.coffeeName, 'Espresso');
    expect(restored.lines.first.lineTotal, closeTo(9.6, 0.001));
  });

  test('corrupt stored JSON falls back to empty state', () async {
    SharedPreferences.setMockInitialValues({
      'cart_v1': 'not json {{{',
      'orders_v1': '42',
    });
    final prefs = await SharedPreferences.getInstance();

    expect(SharedPrefsCartRepository(prefs).load(), isEmpty);
    expect(SharedPrefsOrderRepository(prefs).load(), isEmpty);
  });
}
