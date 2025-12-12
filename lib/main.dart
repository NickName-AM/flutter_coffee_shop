import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/pages/main_page.dart';
import 'package:flutter_coffee_shop/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kaffe',
      theme: AppTheme.lightThemeMode,
      home: MainPage(),
    );
  }
}
