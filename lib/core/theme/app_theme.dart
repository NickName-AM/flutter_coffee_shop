import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final lightThemeMode = ThemeData().copyWith(
    scaffoldBackgroundColor: AppPallete.white,
    appBarTheme: AppBarTheme(
      backgroundColor: AppPallete.white,
      titleTextStyle: GoogleFonts.poppins(
        color: AppPallete.ink,
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: BorderSide.none,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
  );
}
