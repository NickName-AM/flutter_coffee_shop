import 'package:flutter_coffee_shop/data/auth_repository.dart';
import 'package:flutter_coffee_shop/data/cart_repository.dart';
import 'package:flutter_coffee_shop/data/coffee_repository.dart';
import 'package:flutter_coffee_shop/data/favorites_repository.dart';
import 'package:flutter_coffee_shop/data/order_repository.dart';
import 'package:flutter_coffee_shop/data/profile_repository.dart';
import 'package:flutter_coffee_shop/data/rewards_repository.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_coffee_shop/models/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden with the real instance in main() (and with mocks in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope',
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SharedPrefsAuthRepository(ref.watch(sharedPreferencesProvider)),
);

final coffeeRepositoryProvider = Provider<CoffeeRepository>(
  (ref) => LocalCoffeeRepository(),
);

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => SharedPrefsCartRepository(ref.watch(sharedPreferencesProvider)),
);

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) =>
      SharedPrefsFavoritesRepository(ref.watch(sharedPreferencesProvider)),
);

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => SharedPrefsOrderRepository(ref.watch(sharedPreferencesProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SharedPrefsProfileRepository(ref.watch(sharedPreferencesProvider)),
);

final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => SharedPrefsRewardsRepository(ref.watch(sharedPreferencesProvider)),
);

final menuProvider = FutureProvider<List<Coffee>>(
  (ref) => ref.watch(coffeeRepositoryProvider).getMenu(),
);

final storesProvider = Provider<List<Store>>(
  (ref) => const [
    Store(
      id: 'riverside',
      name: 'Kaffe Riverside',
      distanceMiles: 0.3,
      readyMinutes: 8,
    ),
    Store(
      id: 'old_town',
      name: 'Kaffe Old Town',
      distanceMiles: 1.1,
      readyMinutes: 12,
    ),
  ],
);
