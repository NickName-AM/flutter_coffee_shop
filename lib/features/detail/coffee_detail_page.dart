import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CoffeeDetailPage extends ConsumerStatefulWidget {
  static Route route(Coffee coffee) =>
      MaterialPageRoute(builder: (context) => CoffeeDetailPage(coffee: coffee));

  final Coffee coffee;

  const CoffeeDetailPage({super.key, required this.coffee});

  @override
  ConsumerState<CoffeeDetailPage> createState() => _CoffeeDetailPageState();
}

class _CoffeeDetailPageState extends ConsumerState<CoffeeDetailPage> {
  CoffeeSize _size = CoffeeSize.l;
  int _quantity = 1;

  double get _price =>
      widget.coffee.priceFor(_size) * _quantity;

  void _addToCart() {
    ref.read(cartProvider.notifier).add(widget.coffee.id, _size, _quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.coffee.name} (${_size.label}) x$_quantity added to cart',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        // Keep clear of the floating bottom nav bar.
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 35,
                margin: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppPallete.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(spreadRadius: 0.3, color: AppPallete.grey),
                  ],
                ),
                child: const Icon(Icons.chevron_left),
              ),
            ),
            Expanded(
              child: Text(
                widget.coffee.name,
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: CoffeeSize.values
                              .map(
                                (size) => GestureDetector(
                                  onTap: () => setState(() => _size = size),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    margin: const EdgeInsets.only(bottom: 15),
                                    width: 52,
                                    height: 52,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: size == _size
                                          ? AppPallete.bgYellow
                                          : AppPallete.lightGrey,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Text(
                                      size.label,
                                      style: textTheme.titleMedium!.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        Image.asset(widget.coffee.imagePath, width: 180),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      widget.coffee.description,
                      style: textTheme.bodyMedium!.copyWith(
                        color: AppPallete.darkGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Quantity stepper
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_quantity > 1) {
                            setState(() => _quantity--);
                          }
                        },
                        child: Container(
                          width: 70,
                          height: 70,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppPallete.lightGrey,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(35),
                              bottomRight: Radius.circular(35),
                            ),
                          ),
                          child: const Text(
                            '-',
                            style: TextStyle(fontSize: 40),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppPallete.bgYellow,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          _quantity.toString(),
                          style: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _quantity++),
                        child: Container(
                          width: 70,
                          height: 70,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppPallete.lightGrey,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(35),
                              bottomLeft: Radius.circular(35),
                            ),
                          ),
                          child: const Text(
                            '+',
                            style: TextStyle(fontSize: 30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Add to cart bar
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTap: _addToCart,
              child: Container(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 5,
                  top: 5,
                  bottom: 5,
                ),
                decoration: BoxDecoration(
                  color: AppPallete.lightGrey,
                  borderRadius: BorderRadius.circular(35),
                ),
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add to Cart',
                      style: textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      height: double.infinity,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 40,
                      ),
                      decoration: BoxDecoration(
                        color: AppPallete.bgYellow,
                        borderRadius: BorderRadius.circular(35),
                      ),
                      child: Text(
                        formatPrice(_price),
                        style: textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
