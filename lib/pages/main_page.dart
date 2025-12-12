import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/pages/cart_page.dart';
import 'package:flutter_coffee_shop/pages/home_page.dart';
import 'package:flutter_coffee_shop/pages/profile_page.dart';
import 'package:flutter_coffee_shop/theme/app_pallete.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<Widget> _pageList = [HomePage(), CartPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(child: _pageList[_selectedIndex]),

          // Bottom Nav Bar
          Positioned(
            bottom: 20,
            right: 10,
            left: 10,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: AppPallete.black,
                borderRadius: BorderRadius.circular(30),
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = 0;
                      });
                    },
                    child: FaIcon(
                      _selectedIndex == 0
                          ? FontAwesomeIcons.solidHouse
                          : FontAwesomeIcons.house,
                      color: _selectedIndex == 0
                          ? AppPallete.white
                          : AppPallete.grey,
                      size: 20,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = 1;
                      });
                    },
                    child: Icon(
                      _selectedIndex == 1
                          ? Icons.shopping_cart_rounded
                          : Icons.shopping_cart_outlined,
                      color: _selectedIndex == 1
                          ? AppPallete.white
                          : AppPallete.grey,
                      size: 22,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = 2;
                      });
                    },
                    child: FaIcon(
                      _selectedIndex == 2
                          ? FontAwesomeIcons.solidUser
                          : FontAwesomeIcons.user,
                      color: _selectedIndex == 2
                          ? AppPallete.white
                          : AppPallete.grey,
                      size: 20,
                    ),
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
