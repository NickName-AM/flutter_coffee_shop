import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_theme.dart';
import 'package:flutter_coffee_shop/features/shell/main_page.dart';

class KaffeApp extends StatelessWidget {
  const KaffeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kaffe',
      theme: AppTheme.lightThemeMode,
      home: const MainPage(),
    );
  }
}
