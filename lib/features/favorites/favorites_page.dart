import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/detail/coffee_detail_page.dart';
import 'package:flutter_coffee_shop/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_coffee_shop/features/home/widgets/coffee_grid_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoritesProvider);
    final menu = ref.watch(menuProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Favorites',
              style: textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: menu.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) =>
                    const Center(child: Text('Could not load the menu.')),
                data: (coffees) {
                  final favorites = coffees
                      .where((coffee) => favoriteIds.contains(coffee.id))
                      .toList();
                  if (favorites.isEmpty) return const _EmptyFavorites();
                  return GridView.builder(
                    padding: const EdgeInsets.only(bottom: 110),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 168,
                        ),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) => GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        CoffeeDetailPage.route(favorites[index]),
                      ),
                      child: CoffeeGridCard(coffee: favorites[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite_border, size: 48, color: AppPallete.grey),
          const SizedBox(height: 10),
          Text(
            'No favorites yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap the heart on a coffee to save it here.',
            style: TextStyle(color: AppPallete.grey),
          ),
        ],
      ),
    );
  }
}
