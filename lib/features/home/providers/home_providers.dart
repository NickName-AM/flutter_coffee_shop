import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

/// null means "All".
final selectedCategoryProvider = StateProvider<CoffeeCategory?>((ref) => null);

/// Menu narrowed by search query and selected category chip.
final filteredMenuProvider = Provider<AsyncValue<List<Coffee>>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryProvider);

  return ref.watch(menuProvider).whenData(
    (menu) => menu
        .where(
          (coffee) =>
              (category == null || coffee.category == category) &&
              (query.isEmpty ||
                  coffee.name.toLowerCase().contains(query) ||
                  coffee.flavor.toLowerCase().contains(query) ||
                  coffee.category.label.toLowerCase().contains(query)),
        )
        .toList(),
  );
});
