import 'package:flutter_coffee_shop/models/coffee.dart';

/// A cart line. Identity is (coffeeId, size) — the same coffee in two sizes
/// is two separate lines. Prices are always computed against the current
/// menu, never stored here.
class CartItem {
  final String coffeeId;
  final CoffeeSize size;
  final int quantity;

  const CartItem({
    required this.coffeeId,
    required this.size,
    required this.quantity,
  });

  CartItem copyWith({int? quantity}) => CartItem(
    coffeeId: coffeeId,
    size: size,
    quantity: quantity ?? this.quantity,
  );

  bool matches(String coffeeId, CoffeeSize size) =>
      this.coffeeId == coffeeId && this.size == size;

  Map<String, dynamic> toJson() => {
    'coffeeId': coffeeId,
    'size': size.name,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    coffeeId: json['coffeeId'] as String,
    size: CoffeeSize.values.byName(json['size'] as String),
    quantity: json['quantity'] as int,
  );

  @override
  bool operator ==(Object other) =>
      other is CartItem &&
      other.coffeeId == coffeeId &&
      other.size == size &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(coffeeId, size, quantity);
}
