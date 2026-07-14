import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';

/// Menu source. Future-shaped so a backend implementation can replace
/// [LocalCoffeeRepository] without changing anything downstream.
abstract interface class CoffeeRepository {
  Future<List<Coffee>> getMenu();
}

class LocalCoffeeRepository implements CoffeeRepository {
  static const _menu = [
    Coffee(
      id: 'frap_strawberry',
      name: 'Strawberry Frappuccino',
      category: CoffeeCategory.frappuccino,
      flavor: 'Strawberry',
      description:
          'Blended strawberries and ice topped with whipped cream. '
          'Sweet, cold, and creamy — a summer favorite.',
      rating: 4.5,
      basePrice: 20.00,
      backgroundColor: AppPallete.strawberry,
      imagePath: 'assets/images/frap_strawberry.png',
    ),
    Coffee(
      id: 'frap_caramel',
      name: 'Caramel Frappuccino',
      category: CoffeeCategory.frappuccino,
      flavor: 'Caramel',
      description:
          'Coffee blended with milk, ice, and rich caramel syrup, '
          'finished with a caramel drizzle.',
      rating: 4.2,
      basePrice: 15.00,
      backgroundColor: AppPallete.lightYellow,
      imagePath: 'assets/images/frap_caramel.png',
    ),
    Coffee(
      id: 'frap_choco',
      name: 'Chocolate Frappuccino',
      category: CoffeeCategory.frappuccino,
      flavor: 'Chocolate',
      description:
          'Mocha sauce blended with coffee, milk, and ice. '
          'Dessert in a cup for chocolate lovers.',
      rating: 4.7,
      basePrice: 18.00,
      backgroundColor: AppPallete.mocha,
      imagePath: 'assets/images/frap_choco.png',
    ),
    Coffee(
      id: 'capp_caramel',
      name: 'Caramel Cappuccino',
      category: CoffeeCategory.cappuccino,
      flavor: 'Caramel',
      description:
          'A classic cappuccino sweetened with caramel — espresso, '
          'steamed milk, and a deep layer of foam.',
      rating: 4.2,
      basePrice: 17.00,
      backgroundColor: AppPallete.lightYellow,
      imagePath: 'assets/images/frap_caramel.png',
    ),
    Coffee(
      id: 'capp_classic',
      name: 'Classic Cappuccino',
      category: CoffeeCategory.cappuccino,
      flavor: 'Classic',
      description:
          'Equal parts espresso, steamed milk, and airy foam, '
          'dusted with cocoa. The Italian standard.',
      rating: 4.6,
      basePrice: 14.00,
      backgroundColor: AppPallete.latteBeige,
      imagePath: 'assets/images/frap_choco.png',
    ),
    Coffee(
      id: 'latte_vanilla',
      name: 'Vanilla Latte',
      category: CoffeeCategory.latte,
      flavor: 'Vanilla',
      description:
          'Smooth espresso with steamed milk and vanilla syrup. '
          'Mild, comforting, and lightly sweet.',
      rating: 4.4,
      basePrice: 16.00,
      backgroundColor: AppPallete.latteBeige,
      imagePath: 'assets/images/frap_caramel.png',
    ),
    Coffee(
      id: 'latte_iced',
      name: 'Iced Latte',
      category: CoffeeCategory.latte,
      flavor: 'Iced',
      description:
          'Espresso poured over cold milk and ice. '
          'Refreshing with a clean coffee finish.',
      rating: 4.3,
      basePrice: 15.00,
      backgroundColor: AppPallete.mint,
      imagePath: 'assets/images/frap_strawberry.png',
    ),
    Coffee(
      id: 'esp_single',
      name: 'Espresso',
      category: CoffeeCategory.espresso,
      flavor: 'Classic',
      description:
          'A concentrated single shot with rich crema. '
          'Bold, intense, and straight to the point.',
      rating: 4.8,
      basePrice: 8.00,
      backgroundColor: AppPallete.mocha,
      imagePath: 'assets/images/frap_choco.png',
    ),
    Coffee(
      id: 'esp_macchiato',
      name: 'Espresso Macchiato',
      category: CoffeeCategory.espresso,
      flavor: 'Macchiato',
      description:
          'Espresso "stained" with a dollop of foamed milk — '
          'all the intensity, slightly softened.',
      rating: 4.5,
      basePrice: 10.00,
      backgroundColor: AppPallete.latteBeige,
      imagePath: 'assets/images/frap_caramel.png',
    ),
  ];

  @override
  Future<List<Coffee>> getMenu() async => _menu;
}
