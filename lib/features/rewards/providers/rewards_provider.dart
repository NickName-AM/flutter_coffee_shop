import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stars needed to reach the Gold tier.
const int goldThreshold = 500;

/// Cost of a free drink — also the "1 free drink ready" cue on the card.
const int freeDrinkCost = 300;

class StarsNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(rewardsRepositoryProvider).load();

  void earn(int amount) {
    if (amount <= 0) return;
    state += amount;
    _persist();
  }

  /// Returns false (and changes nothing) when the balance can't cover [cost].
  bool redeem(int cost) {
    if (state < cost) return false;
    state -= cost;
    _persist();
    return true;
  }

  void _persist() => ref.read(rewardsRepositoryProvider).save(state);
}

final starsProvider = NotifierProvider<StarsNotifier, int>(StarsNotifier.new);
