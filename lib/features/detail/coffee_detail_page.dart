import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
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
  late CoffeeTemperature _temperature;
  MilkOption _milk = MilkOption.whole;
  int _shots = 1;

  @override
  void initState() {
    super.initState();
    _temperature = widget.coffee.category == CoffeeCategory.frappuccino
        ? CoffeeTemperature.iced
        : CoffeeTemperature.hot;
  }

  double get _price =>
      widget.coffee.priceFor(_size) +
      _milk.surcharge +
      (_shots - 1) * extraShotPrice;

  void _addToCart() {
    ref
        .read(cartProvider.notifier)
        .add(
          widget.coffee.id,
          _size,
          1,
          temperature: _temperature,
          milk: _milk,
          shots: _shots,
        );
    showAppNotice(
      context,
      '${widget.coffee.name} (${_size.label}) added to cart',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: ScreenHeader(title: 'Customize'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 168,
                        height: 168,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.coffee.backgroundColor,
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          widget.coffee.imagePath,
                          height: 150,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            widget.coffee.name,
                            style: textTheme.titleLarge!.copyWith(
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatPrice(_price),
                          style: textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('TEMPERATURE'),
                    _SegmentedControl(
                      options: CoffeeTemperature.values
                          .map((temperature) => temperature.label)
                          .toList(),
                      selectedIndex: _temperature.index,
                      onSelected: (index) => setState(
                        () =>
                            _temperature = CoffeeTemperature.values[index],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('SIZE'),
                    Row(
                      children: [
                        for (final size in CoffeeSize.values) ...[
                          Expanded(child: _sizeOption(size, textTheme)),
                          if (size != CoffeeSize.values.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('MILK'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final milk in MilkOption.values)
                          _milkChip(milk, textTheme),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Espresso shots',
                          style: textTheme.titleSmall!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        _ShotStepper(
                          shots: _shots,
                          onChanged: (shots) =>
                              setState(() => _shots = shots),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'First shot included · ${formatPrice(extraShotPrice)} per extra shot',
                      style: textTheme.bodySmall!.copyWith(
                        color: AppPallete.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: AppPallete.white,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
        child: SafeArea(
          top: false,
          child: GestureDetector(
            onTap: _addToCart,
            child: Container(
              height: 58,
              padding: const EdgeInsets.only(left: 22, right: 6),
              decoration: BoxDecoration(
                color: AppPallete.navBlack,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add to Cart',
                    style: textTheme.titleMedium!.copyWith(
                      color: AppPallete.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 18,
                    ),
                    decoration: BoxDecoration(
                      color: AppPallete.bgYellow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      formatPrice(_price),
                      style: textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sizeOption(CoffeeSize size, TextTheme textTheme) {
    final isSelected = size == _size;
    final delta = widget.coffee.sizeDelta(size);

    return GestureDetector(
      onTap: () => setState(() => _size = size),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppPallete.bgYellow : null,
          border: isSelected
              ? null
              : Border.all(color: AppPallete.outline, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              size.label,
              style: textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '+${formatPrice(delta)}',
              style: textTheme.labelSmall!.copyWith(
                color: isSelected
                    ? AppPallete.onYellow
                    : AppPallete.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _milkChip(MilkOption milk, TextTheme textTheme) {
    final isSelected = milk == _milk;
    final label = milk.surcharge > 0
        ? '${milk.label} +${formatPrice(milk.surcharge)}'
        : milk.label;

    return GestureDetector(
      onTap: () => setState(() => _milk = milk),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppPallete.ink : AppPallete.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: textTheme.labelMedium!.copyWith(
            color: isSelected ? AppPallete.white : AppPallete.darkGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: AppPallete.textMuted,
        ),
      ),
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _SegmentedControl({
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPallete.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (var index = 0; index < options.length; index++)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == selectedIndex ? AppPallete.white : null,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: index == selectedIndex
                        ? const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    options[index],
                    style: textTheme.labelLarge!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: index == selectedIndex
                          ? AppPallete.ink
                          : AppPallete.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShotStepper extends StatelessWidget {
  static const _maxShots = 4;

  final int shots;
  final ValueChanged<int> onChanged;

  const _ShotStepper({required this.shots, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPallete.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(Icons.remove, () {
            if (shots > 1) onChanged(shots - 1);
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              shots.toString(),
              style: textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _button(Icons.add, () {
            if (shots < _maxShots) onChanged(shots + 1);
          }),
        ],
      ),
    );
  }

  Widget _button(IconData icon, VoidCallback onTap) {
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
        child: Icon(icon, size: 16, color: AppPallete.ink),
      ),
    );
  }
}
