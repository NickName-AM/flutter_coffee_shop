import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/cart/providers/orders_provider.dart';
import 'package:flutter_coffee_shop/features/checkout/providers/checkout_providers.dart';
import 'package:flutter_coffee_shop/features/orders/order_tracking_page.dart';
import 'package:flutter_coffee_shop/features/pickup/providers/pickup_providers.dart';
import 'package:flutter_coffee_shop/features/pickup/store_picker_page.dart';
import 'package:flutter_coffee_shop/features/rewards/providers/rewards_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const CheckoutPage());

  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  late final TextEditingController _promoController;

  @override
  void initState() {
    super.initState();
    _promoController = TextEditingController();
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    if (code == promoCode) {
      ref.read(appliedPromoProvider.notifier).state = code;
      FocusScope.of(context).unfocus();
      showAppNotice(context, 'Promo applied — 10% off');
    } else if (code.isEmpty) {
      showAppNotice(
        context,
        'Enter a promo code',
        icon: Icons.info_outline_rounded,
      );
    } else {
      showAppNotice(
        context,
        'Invalid promo code',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  void _pickPayment() {
    const methods = ['Visa •••• 4242', 'Apple Pay', 'Pay in store'];
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment method',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final method in methods)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(method),
                  trailing: ref.read(paymentMethodProvider) == method
                      ? const Icon(Icons.check_rounded, color: AppPallete.ink)
                      : null,
                  onTap: () {
                    ref.read(paymentMethodProvider.notifier).state = method;
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _pay() {
    final cart = ref.read(cartProvider);
    final menu = ref.read(menuProvider).valueOrNull;
    if (menu == null || cart.isEmpty) return;

    final subtotal = ref.read(cartTotalProvider);
    final promo = ref.read(appliedPromoProvider);
    final discount = promo == null ? 0.0 : subtotal * promoRate;
    final store = ref.read(selectedStoreProvider);

    final order = ref
        .read(ordersProvider.notifier)
        .placeOrder(
          cart,
          menu,
          storeName: store.name,
          readyMinutes: store.readyMinutes,
          taxRate: checkoutTaxRate,
          tipRate: ref.read(tipRateProvider),
          discount: discount,
        );
    ref.read(starsProvider.notifier).earn(order.starsEarned);
    ref.read(cartProvider.notifier).clear();
    ref.read(appliedPromoProvider.notifier).state = null;

    Navigator.pushReplacement(context, OrderTrackingPage.route(order));
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final menu = ref.watch(menuProvider).valueOrNull ?? [];
    final subtotal = ref.watch(cartTotalProvider);
    final tipRate = ref.watch(tipRateProvider);
    final promo = ref.watch(appliedPromoProvider);
    final paymentMethod = ref.watch(paymentMethodProvider);
    final store = ref.watch(selectedStoreProvider);
    final textTheme = Theme.of(context).textTheme;

    final discount = promo == null ? 0.0 : subtotal * promoRate;
    final discounted = subtotal - discount;
    final tax = discounted * checkoutTaxRate;
    final tip = discounted * tipRate;
    final total = discounted + tax + tip;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Checkout'),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _PickupCard(
                      title: 'Pickup · ${store.name}',
                      subtitle: 'Ready in ~${store.readyMinutes} min',
                      onEdit: () =>
                          Navigator.push(context, StorePickerPage.route()),
                    ),
                    const SizedBox(height: 12),
                    for (final item in cart)
                      Builder(
                        builder: (context) {
                          final matches = menu.where(
                            (coffee) => coffee.id == item.coffeeId,
                          );
                          if (matches.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          final coffee = matches.first;
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: AppPallete.hairline),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.quantity}× ${coffee.name} (${item.size.label})',
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: AppPallete.darkGrey,
                                        ),
                                      ),
                                      Text(
                                        item.customizationLabel,
                                        style: textTheme.bodySmall!.copyWith(
                                          color: AppPallete.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  formatPrice(
                                    item.unitPrice(coffee) * item.quantity,
                                  ),
                                  style: textTheme.bodyMedium!.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppPallete.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TextField(
                              controller: _promoController,
                              textCapitalization:
                                  TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Add promo code',
                                hintStyle: TextStyle(
                                  color: AppPallete.textMuted,
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _applyPromo,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 18,
                            ),
                            decoration: BoxDecoration(
                              color: AppPallete.ink,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Apply',
                              style: textTheme.labelLarge!.copyWith(
                                color: AppPallete.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickPayment,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppPallete.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 21,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppPallete.ink,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Icon(
                                paymentMethod == 'Pay in store'
                                    ? Icons.storefront_outlined
                                    : Icons.credit_card,
                                size: 13,
                                color: AppPallete.white,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                paymentMethod,
                                style: textTheme.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: AppPallete.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ADD A TIP',
                      style: textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: AppPallete.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final rate in const [0.0, 0.10, 0.15, 0.20]) ...[
                          Expanded(
                            child: _TipOption(
                              rate: rate,
                              isSelected: tipRate == rate,
                              onTap: () => ref
                                  .read(tipRateProvider.notifier)
                                  .state = rate,
                            ),
                          ),
                          if (rate != 0.20) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    _totalRow(textTheme, 'Subtotal', subtotal),
                    if (promo != null)
                      _totalRow(
                        textTheme,
                        'Promo ($promo)',
                        -discount,
                      ),
                    _totalRow(textTheme, 'Tax', tax),
                    _totalRow(
                      textTheme,
                      'Tip (${(tipRate * 100).round()}%)',
                      tip,
                    ),
                    const Divider(height: 20, color: AppPallete.outline),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          formatPrice(total),
                          style: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: cart.isEmpty ? null : _pay,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppPallete.navBlack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: AppPallete.white,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'Pay ${formatPrice(total)}',
                        style: textTheme.titleMedium!.copyWith(
                          color: AppPallete.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalRow(TextTheme textTheme, String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodyMedium!.copyWith(
              color: AppPallete.textSecondary,
            ),
          ),
          Text(
            '${amount < 0 ? '−' : ''}${formatPrice(amount.abs())}',
            style: textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              color: amount < 0 ? AppPallete.success : AppPallete.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onEdit;

  const _PickupCard({
    required this.title,
    required this.subtitle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppPallete.white,
        border: Border.all(color: AppPallete.hairline),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppPallete.latteBeige,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.place_rounded,
              size: 18,
              color: AppPallete.ink,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: textTheme.bodySmall!.copyWith(
                    color: AppPallete.textMuted,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(
              'Edit',
              style: textTheme.labelLarge!.copyWith(
                fontWeight: FontWeight.w600,
                color: AppPallete.onYellow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipOption extends StatelessWidget {
  final double rate;
  final bool isSelected;
  final VoidCallback onTap;

  const _TipOption({
    required this.rate,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = rate == 0 ? 'None' : '${(rate * 100).round()}%';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppPallete.ink : null,
          border: isSelected
              ? null
              : Border.all(color: AppPallete.outline, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: isSelected ? AppPallete.white : AppPallete.darkGrey,
          ),
        ),
      ),
    );
  }
}
