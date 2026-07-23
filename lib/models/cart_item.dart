import 'package:flutter_coffee_shop/models/coffee.dart';

/// A cart line. Identity is (coffeeId, size, temperature, milk, shots) — the
/// same coffee customized differently is a separate line. Prices are always
/// computed against the current menu, never stored here.
class CartItem {
  final String coffeeId;
  final CoffeeSize size;
  final int quantity;
  final CoffeeTemperature temperature;
  final MilkOption milk;

  /// Total espresso shots; the first one is included in the base price.
  final int shots;

  const CartItem({
    required this.coffeeId,
    required this.size,
    required this.quantity,
    this.temperature = CoffeeTemperature.hot,
    this.milk = MilkOption.whole,
    this.shots = 1,
  });

  CartItem copyWith({int? quantity}) => CartItem(
    coffeeId: coffeeId,
    size: size,
    quantity: quantity ?? this.quantity,
    temperature: temperature,
    milk: milk,
    shots: shots,
  );

  bool sameLine(CartItem other) =>
      coffeeId == other.coffeeId &&
      size == other.size &&
      temperature == other.temperature &&
      milk == other.milk &&
      shots == other.shots;

  double unitPrice(Coffee coffee) =>
      coffee.priceFor(size) + milk.surcharge + (shots - 1) * extraShotPrice;

  String get customizationLabel {
    final parts = ['${temperature.label} · ${milk.label} milk'];
    if (shots > 1) parts.add('$shots shots');
    return parts.join(' · ');
  }

  Map<String, dynamic> toJson() => {
    'coffeeId': coffeeId,
    'size': size.name,
    'quantity': quantity,
    'temperature': temperature.name,
    'milk': milk.name,
    'shots': shots,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    coffeeId: json['coffeeId'] as String,
    size: CoffeeSize.values.byName(json['size'] as String),
    quantity: json['quantity'] as int,
    temperature: json['temperature'] == null
        ? CoffeeTemperature.hot
        : CoffeeTemperature.values.byName(json['temperature'] as String),
    milk: json['milk'] == null
        ? MilkOption.whole
        : MilkOption.values.byName(json['milk'] as String),
    shots: json['shots'] as int? ?? 1,
  );

  @override
  bool operator ==(Object other) =>
      other is CartItem && sameLine(other) && other.quantity == quantity;

  @override
  int get hashCode =>
      Object.hash(coffeeId, size, quantity, temperature, milk, shots);
}
