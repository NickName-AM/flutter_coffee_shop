import 'package:flutter_coffee_shop/models/coffee.dart';

/// A snapshot of one purchased line. Denormalized (name/price copied in) so
/// order history stays correct even if the menu changes later.
class OrderLine {
  final String coffeeName;
  final CoffeeSize size;
  final int quantity;
  final double unitPrice;

  const OrderLine({
    required this.coffeeName,
    required this.size,
    required this.quantity,
    required this.unitPrice,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    'coffeeName': coffeeName,
    'size': size.name,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    coffeeName: json['coffeeName'] as String,
    size: CoffeeSize.values.byName(json['size'] as String),
    quantity: json['quantity'] as int,
    unitPrice: (json['unitPrice'] as num).toDouble(),
  );
}

class Order {
  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final double total;
  final String status;

  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.total,
    this.status = 'placed',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'placedAt': placedAt.toIso8601String(),
    'lines': lines.map((line) => line.toJson()).toList(),
    'total': total,
    'status': status,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    placedAt: DateTime.parse(json['placedAt'] as String),
    lines: (json['lines'] as List)
        .map((line) => OrderLine.fromJson(line as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num).toDouble(),
    status: json['status'] as String? ?? 'placed',
  );
}
