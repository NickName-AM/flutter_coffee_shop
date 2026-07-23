import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/cart_item.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => ref.watch(cartRepositoryProvider).load();

  void add(
    String coffeeId,
    CoffeeSize size,
    int quantity, {
    CoffeeTemperature temperature = CoffeeTemperature.hot,
    MilkOption milk = MilkOption.whole,
    int shots = 1,
  }) {
    final line = CartItem(
      coffeeId: coffeeId,
      size: size,
      quantity: quantity,
      temperature: temperature,
      milk: milk,
      shots: shots,
    );
    final index = state.indexWhere((item) => item.sameLine(line));
    if (index >= 0) {
      final merged = state[index].copyWith(
        quantity: state[index].quantity + quantity,
      );
      state = [...state]..[index] = merged;
    } else {
      state = [...state, line];
    }
    _persist();
  }

  void updateQuantity(CartItem line, int quantity) {
    if (quantity <= 0) {
      remove(line);
      return;
    }
    state = [
      for (final item in state)
        item.sameLine(line) ? item.copyWith(quantity: quantity) : item,
    ];
    _persist();
  }

  void remove(CartItem line) {
    state = state.where((item) => !item.sameLine(line)).toList();
    _persist();
  }

  void clear() {
    state = [];
    _persist();
  }

  void _persist() => ref.read(cartRepositoryProvider).save(state);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

final cartCountProvider = Provider<int>(
  (ref) => ref
      .watch(cartProvider)
      .fold(0, (total, item) => total + item.quantity),
);

/// Cart total priced against the current menu. 0 while the menu loads or if
/// a cart line no longer exists on the menu.
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  final menu = ref.watch(menuProvider).valueOrNull;
  if (menu == null) return 0;

  return cart.fold(0, (total, item) {
    final coffee = menu.where((coffee) => coffee.id == item.coffeeId);
    if (coffee.isEmpty) return total;
    return total + item.unitPrice(coffee.first) * item.quantity;
  });
});
