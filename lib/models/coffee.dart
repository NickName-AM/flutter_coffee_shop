import 'dart:ui';

enum CoffeeCategory {
  frappuccino('Frappuccino'),
  cappuccino('Cappuccino'),
  latte('Latte'),
  espresso('Espresso');

  const CoffeeCategory(this.label);

  final String label;
}

enum CoffeeSize {
  s('S', 0.6),
  m('M', 0.8),
  l('L', 1.0),
  xl('XL', 1.2);

  const CoffeeSize(this.label, this.multiplier);

  final String label;
  final double multiplier;
}

class Coffee {
  final String id;
  final String name;
  final CoffeeCategory category;
  final String flavor;
  final String description;
  final double rating;
  final double basePrice;
  final Color backgroundColor;
  final String imagePath;

  const Coffee({
    required this.id,
    required this.name,
    required this.category,
    required this.flavor,
    required this.description,
    required this.rating,
    required this.basePrice,
    required this.backgroundColor,
    required this.imagePath,
  });

  double priceFor(CoffeeSize size) => basePrice * size.multiplier;

  @override
  bool operator ==(Object other) => other is Coffee && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
