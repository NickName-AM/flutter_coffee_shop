import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/utils/formatters.dart';
import 'package:flutter_coffee_shop/features/cart/providers/orders_provider.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/providers/rewards_provider.dart';
import 'package:flutter_coffee_shop/features/rewards/rewards_page.dart';
import 'package:flutter_coffee_shop/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider);
    final nameController = TextEditingController(text: profile.name);
    final emailController = TextEditingController(text: profile.email);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      ref.read(profileProvider.notifier).update(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
      );
    }
    nameController.dispose();
    emailController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final orders = ref.watch(ordersProvider);
    final stars = ref.watch(starsProvider);
    final textTheme = Theme.of(context).textTheme;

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
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      profile.email,
                      style: textTheme.bodySmall!.copyWith(
                        color: AppPallete.grey,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _editProfile(context, ref),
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
          Text(
            'Order history',
            style: textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (orders.isEmpty)
            const Text(
              'No orders yet. Your placed orders will show up here.',
              style: TextStyle(color: AppPallete.grey),
            )
          else
            ...orders.map((order) => _OrderTile(order: order)),

          const SizedBox(height: 30),
          Text(
            'Settings',
            style: textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Notifications'),
            value: profile.notificationsEnabled,
            onChanged: (value) => ref
                .read(profileProvider.notifier)
                .setNotificationsEnabled(value),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('About'),
            subtitle: Text('Kaffe v1.0.0'),
            leading: Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;

  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppPallete.lightGrey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMM d, y · h:mm a').format(order.placedAt),
                style: textTheme.bodySmall!.copyWith(color: AppPallete.grey),
              ),
              Text(
                formatPrice(order.total),
                style: textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...order.lines.map(
            (line) => Text(
              '${line.quantity}x ${line.coffeeName} (${line.size.label})',
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
