import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';

class SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;

  const SearchBox({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        hintText: hintText,
        filled: true,
        fillColor: AppPallete.lightGrey,
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Icon(Icons.search_rounded, color: AppPallete.mediumGrey, size: 16),
        ),
        hintStyle: TextStyle(color: AppPallete.mediumGrey, fontSize: 12),
        prefixIconConstraints: BoxConstraints(minWidth: 40, minHeight: 40),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
