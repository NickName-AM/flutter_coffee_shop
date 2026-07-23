import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/checkout/checkout_page.dart';
import 'package:flutter_coffee_shop/models/cart_item.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final menu = ref.watch(menuProvider);
    final total = ref.watch(cartTotalProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Cart',
              style: textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: cart.isEmpty
                  ? const _EmptyCart()
                  : menu.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) =>
                          Center(child: Text('Could not load the menu.')),
                      data: (coffees) => ListView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: cart.length,
                        itemBuilder: (context, index) {
                          final item = cart[index];
                          final matches = coffees.where(
                            (coffee) => coffee.id == item.coffeeId,
                          );
                          if (matches.isEmpty) return const SizedBox.shrink();
                          return _CartLine(item: item, coffee: matches.first);
                        },
                      ),
                    ),
            ),
            if (cart.isNotEmpty) ...[
              const SizedBox(height: 10),
              _CheckoutBar(total: total),
              const SizedBox(height: 90),
            ],
          ],
        ),
      ),
    );
  }
}

class _CartLine extends ConsumerWidget {
  final CartItem item;
  final Coffee coffee;

  const _CartLine({required this.item, required this.coffee});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final notifier = ref.read(cartProvider.notifier);

    return Dismissible(
      key: ValueKey(
        '${item.coffeeId}-${item.size.name}-${item.temperature.name}-'
        '${item.milk.name}-${item.shots}',
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => notifier.remove(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppPallete.danger,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: AppPallete.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppPallete.lightGrey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: coffee.backgroundColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.asset(coffee.imagePath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coffee.name,
                    style: textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Size ${item.size.label} · ${item.customizationLabel}',
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    formatPrice(item.unitPrice(coffee)),
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.grey,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _StepButton(
                  icon: Icons.remove,
                  onTap: () =>
                      notifier.updateQuantity(item, item.quantity - 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    item.quantity.toString(),
                    style: textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  onTap: () =>
                      notifier.updateQuantity(item, item.quantity + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppPallete.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final double total;

  const _CheckoutBar({required this.total});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => Navigator.push(context, CheckoutPage.route()),
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 5, top: 5, bottom: 5),
        decoration: BoxDecoration(
          color: AppPallete.navBlack,
          borderRadius: BorderRadius.circular(35),
        ),
        height: 70,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Checkout',
              style: textTheme.titleMedium!.copyWith(
                color: AppPallete.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              height: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 30,
              ),
              decoration: BoxDecoration(
                color: AppPallete.bgYellow,
                borderRadius: BorderRadius.circular(35),
              ),
              child: Text(
                formatPrice(total),
                style: textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 48,
            color: AppPallete.grey,
          ),
          const SizedBox(height: 10),
          Text(
            'Your cart is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Add a coffee from the menu to get started.',
            style: TextStyle(color: AppPallete.grey),
          ),
        ],
      ),
    );
  }
}
