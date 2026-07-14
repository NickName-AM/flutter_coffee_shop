import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/order_placed_page.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/cart/providers/orders_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void showCheckoutSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (context) => const CheckoutSheet(),
  );
}

class CheckoutSheet extends ConsumerWidget {
  const CheckoutSheet({super.key});

  void _placeOrder(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider);
    final menu = ref.read(menuProvider).valueOrNull;
    if (menu == null || cart.isEmpty) return;

    final order = ref.read(ordersProvider.notifier).placeOrder(cart, menu);
    ref.read(cartProvider.notifier).clear();

    Navigator.pop(context); // close the sheet
    Navigator.push(context, OrderPlacedPage.route(order));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final menu = ref.watch(menuProvider).valueOrNull ?? [];
    final total = ref.watch(cartTotalProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order summary',
              style: textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            for (final item in cart)
              Builder(
                builder: (context) {
                  final matches = menu.where(
                    (coffee) => coffee.id == item.coffeeId,
                  );
                  if (matches.isEmpty) return const SizedBox.shrink();
                  final coffee = matches.first;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${coffee.name} (${item.size.label})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          formatPrice(
                            coffee.priceFor(item.size) * item.quantity,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: textTheme.titleMedium),
                Text(
                  formatPrice(total),
                  style: textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppPallete.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => _placeOrder(context, ref),
                child: const Text('Place order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
