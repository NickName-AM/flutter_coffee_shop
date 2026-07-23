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

enum CoffeeTemperature {
  hot('Hot'),
  iced('Iced');

  const CoffeeTemperature(this.label);

  final String label;
}

enum MilkOption {
  whole('Whole', 0),
  oat('Oat', 0.80),
  almond('Almond', 0),
  skim('Skim', 0);

  const MilkOption(this.label, this.surcharge);

  final String label;
  final double surcharge;
}

/// Price of each espresso shot beyond the one included in the drink.
const double extraShotPrice = 1.00;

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

  /// Price added by picking [size] instead of the smallest size.
  double sizeDelta(CoffeeSize size) =>
      basePrice * (size.multiplier - CoffeeSize.s.multiplier);

  @override
  bool operator ==(Object other) => other is Coffee && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
