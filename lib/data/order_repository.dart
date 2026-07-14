import 'dart:convert';

import 'package:flutter_coffee_shop/models/order.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OrderRepository {
  List<Order> load();
  Future<void> save(List<Order> orders);
}

class SharedPrefsOrderRepository implements OrderRepository {
  static const _key = 'orders_v1';

  final SharedPreferences prefs;

  SharedPrefsOrderRepository(this.prefs);

  @override
  List<Order> load() {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((order) => Order.fromJson(order as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> save(List<Order> orders) => prefs.setString(
    _key,
    jsonEncode(orders.map((order) => order.toJson()).toList()),
  );
}
