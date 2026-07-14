import 'dart:convert';

import 'package:flutter_coffee_shop/models/cart_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class CartRepository {
  List<CartItem> load();
  Future<void> save(List<CartItem> items);
}

class SharedPrefsCartRepository implements CartRepository {
  static const _key = 'cart_v1';

  final SharedPreferences prefs;

  SharedPrefsCartRepository(this.prefs);

  @override
  List<CartItem> load() {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> save(List<CartItem> items) => prefs.setString(
    _key,
    jsonEncode(items.map((item) => item.toJson()).toList()),
  );
}
