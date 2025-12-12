import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/theme/app_pallete.dart';

class CoffeeData {
  final List<Coffee> data = [
    Coffee(
      coffeeType: "Frappuccino",
      coffeeFlavor: "Strawberry",
      rating: 4.5,
      price: 20.00,
      backgroundColor: AppPallete.strawberry,
      imagePath: "assets/images/frap_strawberry.png",
    ),
    Coffee(
      coffeeType: "Frappuccino",
      coffeeFlavor: "Caramel",
      rating: 4.2,
      price: 15.00,
      backgroundColor: AppPallete.lightYellow,
      imagePath: "assets/images/frap_caramel.png",
    ),
    Coffee(
      coffeeType: "Cappuccino",
      coffeeFlavor: "Caramel",
      rating: 4.2,
      price: 17.00,
      backgroundColor: AppPallete.lightYellow,
      imagePath: "assets/images/frap_caramel.png",
    ),
  ];

  List<Coffee> filterByType(String coffeeType) {
    return data
        .where(
          (coffee) =>
              coffee.coffeeType.toLowerCase() == coffeeType.toLowerCase(),
        )
        .toList();
  }
}
