import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/providers/rewards_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/rewards_page.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class OrderTrackingPage extends ConsumerStatefulWidget {
  static Route route(Order order) =>
      MaterialPageRoute(builder: (context) => OrderTrackingPage(order: order));

  final Order order;

  const OrderTrackingPage({super.key, required this.order});

  @override
  ConsumerState<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends ConsumerState<OrderTrackingPage> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // The "Preparing" step flips to "Ready for pickup" when readyBy passes.
    _ticker = Timer.periodic(
      const Duration(seconds: 5),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  bool get _isReady =>
      widget.order.readyBy != null &&
      !DateTime.now().isBefore(widget.order.readyBy!);

  void _reorder() {
    // Order lines only store names, so match them back onto the menu.
    final menu = ref.read(menuProvider).valueOrNull;
    if (menu == null) return;
    final cart = ref.read(cartProvider.notifier);
    for (final line in widget.order.lines) {
      final matches = menu.where((coffee) => coffee.name == line.coffeeName);
      if (matches.isEmpty) continue;
      cart.add(matches.first.id, line.size, line.quantity);
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final stars = ref.watch(starsProvider);
    final textTheme = Theme.of(context).textTheme;
    final isReady = _isReady;

    final toGold = goldThreshold - stars;
    final balanceLine = toGold > 0
        ? 'New balance $stars — $toGold to Gold'
        : 'New balance $stars — you reached Gold!';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppPallete.success,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 30,
                                color: AppPallete.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Order confirmed',
                              style: textTheme.headlineSmall!.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.id} · ${order.storeName}',
                              style: textTheme.bodySmall!.copyWith(
                                color: AppPallete.textMuted,
                              ),
                            ),
                            if (order.readyBy != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPallete.bgYellow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Ready by ${DateFormat('h:mm a').format(order.readyBy!)}',
                                  style: textTheme.labelMedium!.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppPallete.onYellow,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _TimelineStep(
                        title: 'Order received',
                        subtitle: DateFormat('h:mm a').format(order.placedAt),
                        state: _StepState.done,
                      ),
                      _TimelineStep(
                        title: 'Preparing your order',
                        subtitle: isReady ? null : 'Now — barista started',
                        state: isReady ? _StepState.done : _StepState.active,
                      ),
                      _TimelineStep(
                        title: 'Ready for pickup',
                        state: isReady ? _StepState.active : _StepState.idle,
                      ),
                      const _TimelineStep(
                        title: 'Picked up',
                        state: _StepState.idle,
                        isLast: true,
                      ),
                      const SizedBox(height: 8),
                      if (order.starsEarned > 0)
                        GestureDetector(
                          onTap: () =>
                              Navigator.push(context, RewardsPage.route()),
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
                                Text(
                                  '★',
                                  style: textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '+${order.starsEarned} ★ earned',
                                        style: textTheme.titleSmall!.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        balanceLine,
                                        style: textTheme.bodySmall!.copyWith(
                                          color: AppPallete.onYellow,
                                        ),
                                      ),
                                    ],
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
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => showAppNotice(
                  context,
                  "You're watching live — the timeline updates on its own",
                  icon: Icons.sensors_rounded,
                ),
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPallete.navBlack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Track live',
                    style: textTheme.titleMedium!.copyWith(
                      color: AppPallete.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              GestureDetector(
                onTap: _reorder,
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppPallete.outline, width: 1.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Reorder',
                    style: textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                child: Text(
                  'Back to home',
                  style: textTheme.labelLarge!.copyWith(
                    color: AppPallete.textSecondary,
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

enum _StepState { done, active, idle }

class _TimelineStep extends StatelessWidget {
  final String title;
  final String? subtitle;
  final _StepState state;
  final bool isLast;

  const _TimelineStep({
    required this.title,
    required this.state,
    this.subtitle,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final dot = switch (state) {
      _StepState.done => Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppPallete.ink,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 12, color: AppPallete.white),
      ),
      _StepState.active => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: AppPallete.bgYellow,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppPallete.bgYellow.withValues(alpha: 0.4),
              spreadRadius: 4,
            ),
          ],
        ),
      ),
      _StepState.idle => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: AppPallete.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppPallete.timelineIdle, width: 2),
        ),
      ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              dot,
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: state == _StepState.done
                        ? AppPallete.ink
                        : AppPallete.timelineIdle,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: state == _StepState.idle
                        ? AppPallete.textMuted
                        : AppPallete.ink,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
