import 'dart:math';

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
  /// Tax and tip are applied to the discounted subtotal; stars are earned
  /// one per discounted dollar.
  Order placeOrder(
    List<CartItem> cart,
    List<Coffee> menu, {
    String storeName = '',
    int readyMinutes = 0,
    double taxRate = 0,
    double tipRate = 0,
    double discount = 0,
  }) {
    final lines = <OrderLine>[];
    for (final item in cart) {
      final matches = menu.where((coffee) => coffee.id == item.coffeeId);
      if (matches.isEmpty) continue;
      lines.add(
        OrderLine(
          coffeeName: matches.first.name,
          size: item.size,
          quantity: item.quantity,
          unitPrice: item.unitPrice(matches.first),
          customization: item.customizationLabel,
        ),
      );
    }

    final subtotal = lines.fold(0.0, (total, line) => total + line.lineTotal);
    final discounted = max(0.0, subtotal - discount);
    final tax = discounted * taxRate;
    final tip = discounted * tipRate;

    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      placedAt: DateTime.now(),
      lines: lines,
      subtotal: subtotal,
      discount: min(discount, subtotal),
      tax: tax,
      tip: tip,
      total: discounted + tax + tip,
      status: 'confirmed',
      storeName: storeName,
      readyBy: readyMinutes > 0
          ? DateTime.now().add(Duration(minutes: readyMinutes))
          : null,
      starsEarned: discounted.floor(),
    );

    state = [order, ...state];
    ref.read(orderRepositoryProvider).save(state);
    return order;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);
