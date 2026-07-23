import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/features/cart/cart_page.dart';
import 'package:flutter_coffee_shop/features/cart/providers/cart_provider.dart';
import 'package:flutter_coffee_shop/features/favorites/favorites_page.dart';
import 'package:flutter_coffee_shop/features/home/home_page.dart';
import 'package:flutter_coffee_shop/features/profile/profile_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int _selectedIndex = 0;

  static const _pages = [
    HomePage(),
    FavoritesPage(),
    CartPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartCountProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _selectedIndex, children: _pages),
          ),

          // Bottom nav bar
          Positioned(
            bottom: 20,
            right: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppPallete.navBlack,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavIcon(
                    isSelected: _selectedIndex == 0,
                    selectedIcon: Icons.home_rounded,
                    unselectedIcon: Icons.home_outlined,
                    label: 'Home',
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 1,
                    selectedIcon: Icons.favorite_rounded,
                    unselectedIcon: Icons.favorite_border_rounded,
                    label: 'Favorites',
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 2,
                    selectedIcon: Icons.shopping_cart_rounded,
                    unselectedIcon: Icons.shopping_cart_outlined,
                    label: 'Cart',
                    badgeCount: cartCount,
                    onTap: () => setState(() => _selectedIndex = 2),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 3,
                    selectedIcon: Icons.person_rounded,
                    unselectedIcon: Icons.person_outline_rounded,
                    label: 'Profile',
                    onTap: () => setState(() => _selectedIndex = 3),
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

class _NavIcon extends StatelessWidget {
  final bool isSelected;
  final IconData selectedIcon;
  final IconData unselectedIcon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavIcon({
    required this.isSelected,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppPallete.white : AppPallete.navInactive;
    final icon = Icon(
      isSelected ? selectedIcon : unselectedIcon,
      color: color,
      size: 22,
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          badgeCount > 0
              ? Badge.count(
                  count: badgeCount,
                  backgroundColor: AppPallete.bgYellow,
                  textColor: AppPallete.ink,
                  child: icon,
                )
              : icon,
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
