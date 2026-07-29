import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/favorite_button.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';

/// Large hero card for the first coffee of the filtered menu.
class FeaturedCoffeeCard extends StatelessWidget {
  final Coffee coffee;

  const FeaturedCoffeeCard({super.key, required this.coffee});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: coffee.backgroundColor,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -6,
            bottom: -10,
            child: Image.asset(coffee.imagePath, height: 175),
          ),
          Positioned(
            left: 18,
            top: 18,
            right: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coffee.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.05,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                _Pill(
                  child: Text(
                    coffee.flavor,
                    style: textTheme.labelSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: FavoriteButton(coffeeId: coffee.id, coffeeName: coffee.name),
          ),
          Positioned(
            top: 60,
            right: 16,
            child: _Pill(
              child: Text(
                '${coffee.rating} ★',
                style: textTheme.labelSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 16,
            child: _Pill(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
              child: Text(
                formatPrice(coffee.basePrice),
                style: textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Pill({
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppPallete.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}
