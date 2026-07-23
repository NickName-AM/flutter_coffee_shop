import 'package:flutter_coffee_shop/models/coffee.dart';

/// A snapshot of one purchased line. Denormalized (name/price copied in) so
/// order history stays correct even if the menu changes later.
class OrderLine {
  final String coffeeName;
  final CoffeeSize size;
  final int quantity;
  final double unitPrice;
  final String customization;

  const OrderLine({
    required this.coffeeName,
    required this.size,
    required this.quantity,
    required this.unitPrice,
    this.customization = '',
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    'coffeeName': coffeeName,
    'size': size.name,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'customization': customization,
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    coffeeName: json['coffeeName'] as String,
    size: CoffeeSize.values.byName(json['size'] as String),
    quantity: json['quantity'] as int,
    unitPrice: (json['unitPrice'] as num).toDouble(),
    customization: json['customization'] as String? ?? '',
  );
}

class Order {
  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final double total;
  final String status;
  final double subtotal;
  final double discount;
  final double tax;
  final double tip;
  final String storeName;
  final DateTime? readyBy;
  final int starsEarned;

  const Order({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.total,
    this.status = 'placed',
    this.subtotal = 0,
    this.discount = 0,
    this.tax = 0,
    this.tip = 0,
    this.storeName = '',
    this.readyBy,
    this.starsEarned = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'placedAt': placedAt.toIso8601String(),
    'lines': lines.map((line) => line.toJson()).toList(),
    'total': total,
    'status': status,
    'subtotal': subtotal,
    'discount': discount,
    'tax': tax,
    'tip': tip,
    'storeName': storeName,
    'readyBy': readyBy?.toIso8601String(),
    'starsEarned': starsEarned,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    placedAt: DateTime.parse(json['placedAt'] as String),
    lines: (json['lines'] as List)
        .map((line) => OrderLine.fromJson(line as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num).toDouble(),
    status: json['status'] as String? ?? 'placed',
    subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
    discount: (json['discount'] as num?)?.toDouble() ?? 0,
    tax: (json['tax'] as num?)?.toDouble() ?? 0,
    tip: (json['tip'] as num?)?.toDouble() ?? 0,
    storeName: json['storeName'] as String? ?? '',
    readyBy: json['readyBy'] == null
        ? null
        : DateTime.parse(json['readyBy'] as String),
    starsEarned: json['starsEarned'] as int? ?? 0,
  );
}
