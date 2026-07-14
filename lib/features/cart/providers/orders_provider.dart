import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/cart_item.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() => ref.watch(orderRepositoryProvider).load();

  /// Snapshots the cart against the menu into an immutable order.
  /// Cart lines whose coffee is missing from the menu are skipped.
  Order placeOrder(List<CartItem> cart, List<Coffee> menu) {
    final lines = <OrderLine>[];
    for (final item in cart) {
      final matches = menu.where((coffee) => coffee.id == item.coffeeId);
      if (matches.isEmpty) continue;
      lines.add(
        OrderLine(
          coffeeName: matches.first.name,
          size: item.size,
          quantity: item.quantity,
          unitPrice: matches.first.priceFor(item.size),
        ),
      );
    }

    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      placedAt: DateTime.now(),
      lines: lines,
      total: lines.fold(0, (total, line) => total + line.lineTotal),
    );

    state = [order, ...state];
    ref.read(orderRepositoryProvider).save(state);
    return order;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);
