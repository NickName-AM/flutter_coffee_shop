import 'package:intl/intl.dart';

/// Fixed symbol/digits so output is locale-independent (keeps tests stable).
final NumberFormat _currency = NumberFormat.currency(
  symbol: '\$',
  decimalDigits: 2,
);

String formatPrice(double price) => _currency.format(price);
