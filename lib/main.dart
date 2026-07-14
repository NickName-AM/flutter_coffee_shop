import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/app.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const KaffeApp(),
    ),
  );
}
