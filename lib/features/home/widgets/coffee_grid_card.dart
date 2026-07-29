import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/favorite_button.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Compact grid tile with a quick-add button (adds one size L, uncustomized).
class CoffeeGridCard extends ConsumerWidget {
  final Coffee coffee;

  const CoffeeGridCard({super.key, required this.coffee});

  void _quickAdd(BuildContext context, WidgetRef ref) {
    ref.read(cartProvider.notifier).add(coffee.id, CoffeeSize.l, 1);
    showAppNotice(context, '${coffee.name} (L) added to cart');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: coffee.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: 2,
            top: 38,
            child: Image.asset(coffee.imagePath, height: 92),
          ),
          Positioned(
            left: 13,
            top: 13,
            // Leaves room for the heart in the top-right corner.
            right: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coffee.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  coffee.category.label,
                  style: textTheme.labelSmall!.copyWith(
                    color: AppPallete.ink.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 13,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              decoration: BoxDecoration(
                color: AppPallete.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                formatPrice(coffee.basePrice),
                style: textTheme.labelMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: FavoriteButton(
              coffeeId: coffee.id,
              coffeeName: coffee.name,
              size: 28,
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: GestureDetector(
              onTap: () => _quickAdd(context, ref),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppPallete.ink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 18, color: AppPallete.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
