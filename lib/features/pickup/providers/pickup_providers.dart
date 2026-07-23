import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedStoreProvider = StateProvider<Store>(
  (ref) => ref.watch(storesProvider).first,
);

/// null means "pickup ASAP".
final pickupTimeProvider = StateProvider<TimeOfDay?>((ref) => null);
