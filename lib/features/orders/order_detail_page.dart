import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/orders/order_tracking_page.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Receipt for one past order: what was bought, what it cost, and a way to
/// buy it again.
class OrderDetailPage extends ConsumerWidget {
  static Route route(Order order) =>
      MaterialPageRoute(builder: (context) => OrderDetailPage(order: order));

  final Order order;

  const OrderDetailPage({super.key, required this.order});

  /// Still being made — the pickup time has not passed yet.
  bool get _isInProgress =>
      order.readyBy != null && DateTime.now().isBefore(order.readyBy!);

  void _reorder(BuildContext context, WidgetRef ref) {
    final menu = ref.read(menuProvider).valueOrNull;
    if (menu == null) {
      showAppNotice(
        context,
        'Menu is still loading — try again in a moment',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final skipped = ref.read(cartProvider.notifier).addOrderLines(
      order.lines,
      menu,
    );
    final added = order.lines.length - skipped;

    if (added == 0) {
      showAppNotice(
        context,
        'Nothing to reorder — these drinks are no longer on the menu',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    showAppNotice(
      context,
      skipped == 0
          ? 'Added $added ${added == 1 ? 'item' : 'items'} back to your cart'
          : 'Added $added back to your cart — $skipped '
                '${skipped == 1 ? 'item is' : 'items are'} off the menu',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Order details'),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    // Receipt head.
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      decoration: BoxDecoration(
                        color: AppPallete.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  order.id,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium!.copyWith(
                                    color: AppPallete.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: _isInProgress
                                      ? AppPallete.bgYellow
                                      : AppPallete.white.withValues(
                                          alpha: 0.14,
                                        ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _isInProgress ? 'In progress' : 'Completed',
                                  style: textTheme.labelSmall!.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _isInProgress
                                        ? AppPallete.ink
                                        : AppPallete.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat(
                              'MMM d, y · h:mm a',
                            ).format(order.placedAt),
                            style: textTheme.bodySmall!.copyWith(
                              color: AppPallete.mediumGrey,
                            ),
                          ),
                          if (order.storeName.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.storefront_outlined,
                                  size: 16,
                                  color: AppPallete.bgYellow,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    order.storeName,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: AppPallete.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Live order — don't duplicate the tracker, link to it.
                    if (_isInProgress) ...[
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          OrderTrackingPage.route(order),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppPallete.bgYellow,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.sensors_rounded,
                                size: 19,
                                color: AppPallete.ink,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Track this order',
                                      style: textTheme.titleSmall!.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Ready by '
                                      '${DateFormat('h:mm a').format(order.readyBy!)}',
                                      style: textTheme.bodySmall!.copyWith(
                                        color: AppPallete.onYellow,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: AppPallete.onYellow,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Text(
                      'ITEMS',
                      style: textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: AppPallete.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final line in order.lines)
                      _OrderLineRow(line: line),

                    const SizedBox(height: 16),
                    _ReceiptRow(label: 'Subtotal', amount: order.subtotal),
                    if (order.discount > 0)
                      _ReceiptRow(
                        label: 'Discount',
                        amount: -order.discount,
                      ),
                    _ReceiptRow(label: 'Tax', amount: order.tax),
                    _ReceiptRow(label: 'Tip', amount: order.tip),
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
                          formatPrice(order.total),
                          style: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    if (order.starsEarned > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppPallete.rewardsBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '★',
                              style: textTheme.titleMedium!.copyWith(
                                color: AppPallete.onYellow,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${order.starsEarned} ★ earned on this order',
                                style: textTheme.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _reorder(context, ref),
                child: Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPallete.navBlack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.replay_rounded,
                        size: 18,
                        color: AppPallete.white,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'Reorder',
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
}

class _OrderLineRow extends StatelessWidget {
  final OrderLine line;

  const _OrderLineRow({required this.line});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppPallete.hairline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppPallete.latteBeige,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${line.quantity}×',
              style: textTheme.labelMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: AppPallete.ink,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${line.coffeeName} (${line.size.label})',
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (line.customization.isNotEmpty)
                  Text(
                    line.customization,
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.textMuted,
                    ),
                  ),
                Text(
                  '${formatPrice(line.unitPrice)} each',
                  style: textTheme.bodySmall!.copyWith(
                    color: AppPallete.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatPrice(line.lineTotal),
            style: textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final double amount;

  const _ReceiptRow({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
