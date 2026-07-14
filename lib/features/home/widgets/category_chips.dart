import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/features/home/providers/home_providers.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryChips extends ConsumerWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip(
            ref,
            label: 'All',
            isSelected: selected == null,
            category: null,
          ),
          for (final category in CoffeeCategory.values)
            _chip(
              ref,
              label: category.label,
              isSelected: selected == category,
              category: category,
            ),
        ],
      ),
    );
  }

  Widget _chip(
    WidgetRef ref, {
    required String label,
    required bool isSelected,
    required CoffeeCategory? category,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () =>
            ref.read(selectedCategoryProvider.notifier).state = category,
        child: Chip(
          label: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppPallete.white : AppPallete.darkGrey,
            ),
          ),
          backgroundColor: isSelected
              ? AppPallete.black
              : AppPallete.lightGrey,
        ),
      ),
    );
  }
}
