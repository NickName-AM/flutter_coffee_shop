import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/favorite_button.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_coffee_shop/features/home/widgets/coffee_grid_card.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pumped(WidgetTester tester, Widget child) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: Scaffold(body: Center(child: child))),
    ),
  );
  return container;
}

void main() {
  testWidgets('tapping the heart toggles the coffee in and out of favorites', (
    tester,
  ) async {
    final container = await _pumped(
      tester,
      const FavoriteButton(coffeeId: 'espresso'),
    );

    expect(container.read(favoritesProvider), isEmpty);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(container.read(favoritesProvider), contains('espresso'));
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(container.read(favoritesProvider), isEmpty);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('the favorite state persists through the repository', (
    tester,
  ) async {
    final container = await _pumped(
      tester,
      const FavoriteButton(coffeeId: 'latte'),
    );

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(container.read(favoritesRepositoryProvider).load(), {'latte'});
  });

  testWidgets('every grid tile carries its own heart', (tester) async {
    const coffee = Coffee(
      id: 'mocha',
      name: 'Chocolate Frappuccino',
      category: CoffeeCategory.frappuccino,
      flavor: 'Chocolate',
      description: 'Blended chocolate with whipped cream.',
      basePrice: 18,
      rating: 4.5,
      backgroundColor: AppPallete.mocha,
      imagePath: 'assets/images/frap_choco.png',
    );

    final container = await _pumped(
      tester,
      const SizedBox(
        width: 180,
        height: 168,
        child: CoffeeGridCard(coffee: coffee),
      ),
    );

    expect(find.byType(FavoriteButton), findsOneWidget);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pumpAndSettle();

    expect(container.read(favoritesProvider), contains('mocha'));
  });
}
