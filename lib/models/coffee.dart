import 'dart:ui';

class Coffee {
  final String coffeeType;
  final String coffeeFlavor;
  final double rating;
  final double price;
  final Color backgroundColor;
  final String imagePath;

  Coffee({
    required this.coffeeType,
    required this.coffeeFlavor,
    required this.rating,
    required this.price,
    required this.backgroundColor,
    required this.imagePath,
  });
}
