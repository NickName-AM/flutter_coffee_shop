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
            right: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppPallete.black,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavIcon(
                    isSelected: _selectedIndex == 0,
                    selectedIcon: Icons.home_rounded,
                    unselectedIcon: Icons.home_outlined,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 1,
                    selectedIcon: Icons.favorite_rounded,
                    unselectedIcon: Icons.favorite_border_rounded,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 2,
                    selectedIcon: Icons.shopping_cart_rounded,
                    unselectedIcon: Icons.shopping_cart_outlined,
                    badgeCount: cartCount,
                    onTap: () => setState(() => _selectedIndex = 2),
                  ),
                  _NavIcon(
                    isSelected: _selectedIndex == 3,
                    selectedIcon: Icons.person_rounded,
                    unselectedIcon: Icons.person_outline_rounded,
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
  final VoidCallback onTap;
  final int badgeCount;

  const _NavIcon({
    required this.isSelected,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      isSelected ? selectedIcon : unselectedIcon,
      color: isSelected ? AppPallete.white : AppPallete.grey,
      size: 22,
    );

    return GestureDetector(
      onTap: onTap,
      child: badgeCount > 0
          ? Badge.count(
              count: badgeCount,
              backgroundColor: AppPallete.yellow,
              textColor: AppPallete.black,
              child: icon,
            )
          : icon,
    );
  }
}
