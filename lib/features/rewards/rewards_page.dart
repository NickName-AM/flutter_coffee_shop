import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/providers/rewards_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RewardsPage extends ConsumerWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const RewardsPage());

  const RewardsPage({super.key});

  Future<void> _redeem(
    BuildContext context,
    WidgetRef ref, {
    required String reward,
    required int cost,
  }) async {
    final stars = ref.read(starsProvider);
    // The overlay must be grabbed before the dialog's await gap.
    final overlay = Overlay.of(context, rootOverlay: true);

    if (stars < cost) {
      showAppNotice(
        context,
        'Not enough stars — you need ${cost - stars} more',
        icon: Icons.error_outline_rounded,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Redeem $reward?'),
        content: Text('This will use $cost ★ of your $stars ★ balance.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppPallete.ink),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );

    if (confirmed == true && ref.read(starsProvider.notifier).redeem(cost)) {
      showAppNoticeIn(overlay, '$reward redeemed — show the barcode in store');
    }
  }

  void _showScanSheet(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Scan in store',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(
                width: 220,
                height: 72,
                child: CustomPaint(painter: _BarcodePainter()),
              ),
              const SizedBox(height: 10),
              Text(
                'KAFFE · ${profile.name.toUpperCase()}',
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  letterSpacing: 2,
                  color: AppPallete.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Show this code at the counter to earn and redeem stars.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppPallete.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stars = ref.watch(starsProvider);
    final textTheme = Theme.of(context).textTheme;

    final isGold = stars >= goldThreshold;
    final progress = (stars / goldThreshold).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppPallete.rewardsBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Kaffe Rewards'),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                      decoration: BoxDecoration(
                        color: AppPallete.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Your stars',
                                style: textTheme.bodySmall!.copyWith(
                                  color: AppPallete.mediumGrey,
                                ),
                              ),
                              if (stars >= freeDrinkCost)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPallete.bgYellow,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '1 free drink ready',
                                    style: textTheme.labelSmall!.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppPallete.ink,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$stars',
                                style: textTheme.displaySmall!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppPallete.bgYellow,
                                ),
                              ),
                              Text(
                                ' ★',
                                style: textTheme.titleLarge!.copyWith(
                                  color: AppPallete.bgYellow,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isGold ? 'Gold' : 'Silver',
                                style: textTheme.bodyMedium!.copyWith(
                                  color: AppPallete.mediumGrey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 9,
                              backgroundColor:
                                  AppPallete.white.withValues(alpha: 0.16),
                              valueColor: const AlwaysStoppedAnimation(
                                AppPallete.bgYellow,
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            isGold
                                ? "You're Gold — free size upgrades all year"
                                : '${goldThreshold - stars} ★ to Gold — free size upgrades for a year',
                            style: textTheme.bodySmall!.copyWith(
                              color: AppPallete.mediumGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Redeem your stars',
                      style: textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _RewardTile(
                      icon: Icons.coffee_outlined,
                      title: 'Free drink · any size',
                      subtitle: stars >= freeDrinkCost
                          ? 'Redeemable now'
                          : 'Keep earning',
                      cost: freeDrinkCost,
                      highlighted: stars >= freeDrinkCost,
                      onTap: () => _redeem(
                        context,
                        ref,
                        reward: 'Free drink',
                        cost: freeDrinkCost,
                      ),
                    ),
                    _RewardTile(
                      icon: Icons.water_drop_outlined,
                      title: 'Oat-milk upgrade',
                      subtitle: 'Any drink',
                      cost: 50,
                      onTap: () => _redeem(
                        context,
                        ref,
                        reward: 'Oat-milk upgrade',
                        cost: 50,
                      ),
                    ),
                    _RewardTile(
                      icon: Icons.add,
                      title: 'Extra espresso shot',
                      subtitle: 'On the house',
                      cost: 25,
                      onTap: () => _redeem(
                        context,
                        ref,
                        reward: 'Extra espresso shot',
                        cost: 25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _showScanSheet(context, ref),
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppPallete.navBlack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 18,
                        color: AppPallete.white,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Scan in store',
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

class _RewardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int cost;
  final bool highlighted;
  final VoidCallback onTap;

  const _RewardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: highlighted ? AppPallete.bgYellow : AppPallete.white,
          border: highlighted
              ? null
              : Border.all(color: AppPallete.hairline),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: highlighted
                    ? AppPallete.ink.withValues(alpha: 0.08)
                    : AppPallete.latteBeige,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppPallete.ink),
            ),
            const SizedBox(width: 12),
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
                      color: highlighted
                          ? AppPallete.onYellow
                          : AppPallete.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 7,
                horizontal: 12,
              ),
              decoration: BoxDecoration(
                color: highlighted ? AppPallete.ink : AppPallete.surface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$cost ★',
                style: textTheme.labelMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: highlighted ? AppPallete.white : AppPallete.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative member barcode for the scan sheet.
class _BarcodePainter extends CustomPainter {
  const _BarcodePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppPallete.ink;
    // Deterministic pseudo-random bar widths.
    const widths = [3, 1, 2, 4, 1, 3, 2, 1, 4, 2, 3, 1, 2, 3, 4, 1, 2, 3];
    final unit =
        size.width / (widths.fold(0, (sum, width) => sum + width) * 1.6);
    var x = 0.0;
    for (final width in widths) {
      canvas.drawRect(Rect.fromLTWH(x, 0, width * unit, size.height), paint);
      x += width * unit * 1.6;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
