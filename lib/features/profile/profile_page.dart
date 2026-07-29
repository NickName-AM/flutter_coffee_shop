import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/features/about/about_page.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/cart/providers/orders_provider.dart';
import 'package:flutter_coffee_shop/features/orders/order_history_page.dart';
import 'package:flutter_coffee_shop/features/profile/edit_profile_page.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/providers/rewards_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/rewards_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How many orders show inline before the list is capped behind "See all".
const int inlineOrderLimit = 3;

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    // The overlay must be grabbed before the dialog's await gap.
    final overlay = Overlay.of(context, rootOverlay: true);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppPallete.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Sign out?'),
        content: const Text(
          'Your cart and stars stay on this device — you can sign back in '
          'any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppPallete.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppPallete.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(authControllerProvider.notifier).signOut();
    showAppNoticeIn(overlay, 'Signed out', icon: Icons.logout_rounded);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final orders = ref.watch(ordersProvider);
    final stars = ref.watch(starsProvider);
    final textTheme = Theme.of(context).textTheme;

    final hasMoreOrders = orders.length > inlineOrderLimit;
    final inlineOrders = hasMoreOrders
        ? orders.take(inlineOrderLimit).toList()
        : orders;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 110),
        children: [
          Text(
            'Profile',
            style: textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  profile.avatarAsset,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => const SizedBox(
                    width: 64,
                    height: 64,
                    child: ColoredBox(
                      color: AppPallete.latteBeige,
                      child: Icon(Icons.person_rounded, color: AppPallete.ink),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall!.copyWith(
                        color: AppPallete.grey,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: () =>
                    Navigator.push(context, EditProfilePage.route()),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Rewards entry
          GestureDetector(
            onTap: () => Navigator.push(context, RewardsPage.route()),
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                color: AppPallete.ink,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Text(
                    '★',
                    style: TextStyle(fontSize: 20, color: AppPallete.bgYellow),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kaffe Rewards',
                          style: textTheme.titleSmall!.copyWith(
                            color: AppPallete.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '$stars ★ · ${stars >= goldThreshold ? 'Gold' : 'Silver'}',
                          style: textTheme.bodySmall!.copyWith(
                            color: AppPallete.mediumGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppPallete.white,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order history',
                  style: textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (hasMoreOrders)
                GestureDetector(
                  onTap: () =>
                      Navigator.push(context, OrderHistoryPage.route()),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    child: Text(
                      'See all (${orders.length})',
                      style: textTheme.labelLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppPallete.onYellow,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (orders.isEmpty)
            const Text(
              'No orders yet. Your placed orders will show up here.',
              style: TextStyle(color: AppPallete.grey),
            )
          else
            for (final order in inlineOrders) OrderSummaryTile(order: order),

          const SizedBox(height: 30),
          Text(
            'Settings',
            style: textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppPallete.white,
              border: Border.all(color: AppPallete.hairline),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Order updates and star drops',
                  trailing: Switch(
                    value: profile.notificationsEnabled,
                    activeThumbColor: AppPallete.white,
                    activeTrackColor: AppPallete.ink,
                    onChanged: (value) => ref
                        .read(profileProvider.notifier)
                        .setNotificationsEnabled(value),
                  ),
                ),
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  title: 'About',
                  subtitle: 'Kaffe v$appVersion',
                  isLast: true,
                  onTap: () => Navigator.push(context, AboutPage.route()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => _signOut(context, ref),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 14,
              ),
              decoration: BoxDecoration(
                color: AppPallete.danger.withValues(alpha: 0.06),
                border: Border.all(
                  color: AppPallete.danger.withValues(alpha: 0.22),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppPallete.danger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: AppPallete.danger,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sign out',
                      style: textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppPallete.danger,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppPallete.danger.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isLast;

  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: AppPallete.hairline),
                ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppPallete.latteBeige,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: AppPallete.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall!.copyWith(
                        color: AppPallete.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppPallete.textMuted,
                ),
          ],
        ),
      ),
    );
  }
}
