import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(favoritesRepositoryProvider).load();

  void toggle(String coffeeId) {
    state = state.contains(coffeeId)
        ? ({...state}..remove(coffeeId))
        : {...state, coffeeId};
    ref.read(favoritesRepositoryProvider).save(state);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);
