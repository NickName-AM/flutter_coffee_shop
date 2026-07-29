import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/features/cart/providers/orders_provider.dart';
import 'package:flutter_coffee_shop/features/orders/order_detail_page.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Every order ever placed, newest first.
class OrderHistoryPage extends ConsumerWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const OrderHistoryPage());

  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Order history'),
              const SizedBox(height: 16),
              Expanded(
                child: orders.isEmpty
                    ? Center(
                        child: Text(
                          'No orders yet.',
                          style: textTheme.bodyMedium!.copyWith(
                            color: AppPallete.textMuted,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 110),
                        children: [
                          Text(
                            '${orders.length} '
                            '${orders.length == 1 ? 'order' : 'orders'}',
                            style: textTheme.bodySmall!.copyWith(
                              color: AppPallete.textMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final order in orders)
                            OrderSummaryTile(order: order),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable order-history row. Shared by the profile tab and this screen.
class OrderSummaryTile extends StatelessWidget {
  final Order order;

  const OrderSummaryTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final itemCount = order.lines.fold(
      0,
      (total, line) => total + line.quantity,
    );

    return GestureDetector(
      onTap: () => Navigator.push(context, OrderDetailPage.route(order)),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppPallete.white,
          border: Border.all(color: AppPallete.hairline),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('MMM d, y · h:mm a').format(order.placedAt),
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatPrice(order.total),
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final line in order.lines)
                        Text(
                          '${line.quantity}× ${line.coffeeName} '
                          '(${line.size.label})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall,
                        ),
                      if (order.storeName.isNotEmpty)
                        Text(
                          '$itemCount ${itemCount == 1 ? 'item' : 'items'} · '
                          '${order.storeName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall!.copyWith(
                            color: AppPallete.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppPallete.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
