import 'package:shared_preferences/shared_preferences.dart';

abstract interface class RewardsRepository {
  int load();
  Future<void> save(int stars);
}

class SharedPrefsRewardsRepository implements RewardsRepository {
  static const _key = 'stars_v1';

  /// Demo seed so the rewards screens have something to show on first launch.
  static const _initialStars = 350;

  final SharedPreferences prefs;

  SharedPrefsRewardsRepository(this.prefs);

  @override
  int load() => prefs.getInt(_key) ?? _initialStars;

  @override
  Future<void> save(int stars) => prefs.setInt(_key, stars);
}
