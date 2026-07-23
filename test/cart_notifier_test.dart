import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('adding the same coffee and size merges quantities', () async {
    final container = await makeContainer();
    final cart = container.read(cartProvider.notifier);

    cart.add('esp_single', CoffeeSize.l, 1);
    cart.add('esp_single', CoffeeSize.l, 2);

    final state = container.read(cartProvider);
    expect(state, hasLength(1));
    expect(state.first.quantity, 3);
  });

  test('same coffee in a different size is a separate line', () async {
    final container = await makeContainer();
    final cart = container.read(cartProvider.notifier);

    cart.add('esp_single', CoffeeSize.s, 1);
    cart.add('esp_single', CoffeeSize.xl, 1);

    expect(container.read(cartProvider), hasLength(2));
  });

  test('same coffee customized differently is a separate line', () async {
    final container = await makeContainer();
    final cart = container.read(cartProvider.notifier);

    cart.add('esp_single', CoffeeSize.l, 1);
    cart.add('esp_single', CoffeeSize.l, 1, milk: MilkOption.oat);
    cart.add('esp_single', CoffeeSize.l, 1, milk: MilkOption.oat);

    final state = container.read(cartProvider);
    expect(state, hasLength(2));
    expect(state.last.quantity, 2);
  });

  test('updateQuantity to zero removes the line; clear empties cart',
      () async {
    final container = await makeContainer();
    final cart = container.read(cartProvider.notifier);

    cart.add('esp_single', CoffeeSize.l, 2);
    cart.updateQuantity(container.read(cartProvider).first, 0);
    expect(container.read(cartProvider), isEmpty);

    cart.add('latte_iced', CoffeeSize.m, 1);
    cart.add('frap_choco', CoffeeSize.l, 1);
    cart.clear();
    expect(container.read(cartProvider), isEmpty);
  });

  test('cart total applies size multipliers against the menu', () async {
    final container = await makeContainer();
    // Espresso basePrice 8.00: XL (1.2) x2 = 19.2, S (0.6) x1 = 4.8.
    container.read(cartProvider.notifier)
      ..add('esp_single', CoffeeSize.xl, 2)
      ..add('esp_single', CoffeeSize.s, 1);

    // Resolve the async menu so cartTotalProvider has data.
    await container.read(menuProvider.future);

    expect(container.read(cartTotalProvider), closeTo(24.0, 0.001));
    expect(container.read(cartCountProvider), 3);
  });

  test('cart total includes milk and extra-shot surcharges', () async {
    final container = await makeContainer();
    // Espresso L 8.00 + oat 0.80 + 2 extra shots 2.00 = 10.80.
    container.read(cartProvider.notifier).add(
      'esp_single',
      CoffeeSize.l,
      1,
      milk: MilkOption.oat,
      shots: 3,
    );

    await container.read(menuProvider.future);

    expect(container.read(cartTotalProvider), closeTo(10.80, 0.001));
  });

  test('cart persists through the repository across containers', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final first = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    first.read(cartProvider.notifier).add('latte_vanilla', CoffeeSize.m, 2);
    first.dispose();

    final second = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(second.dispose);
    final restored = second.read(cartProvider);
    expect(restored, hasLength(1));
    expect(restored.first.coffeeId, 'latte_vanilla');
    expect(restored.first.quantity, 2);
  });
}
