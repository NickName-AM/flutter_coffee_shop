import 'package:flutter_riverpod/flutter_riverpod.dart';

const double checkoutTaxRate = 0.085;

/// The one demo promo code: 10% off the subtotal.
const String promoCode = 'KAFFE10';
const double promoRate = 0.10;

final tipRateProvider = StateProvider<double>((ref) => 0.15);

/// The applied promo code, or null when none is applied.
final appliedPromoProvider = StateProvider<String?>((ref) => null);

final paymentMethodProvider = StateProvider<String>((ref) => 'Visa •••• 4242');
