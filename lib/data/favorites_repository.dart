import 'package:shared_preferences/shared_preferences.dart';

abstract interface class FavoritesRepository {
  Set<String> load();
  Future<void> save(Set<String> ids);
}

class SharedPrefsFavoritesRepository implements FavoritesRepository {
  static const _key = 'favorites_v1';

  final SharedPreferences prefs;

  SharedPrefsFavoritesRepository(this.prefs);

  @override
  Set<String> load() => (prefs.getStringList(_key) ?? []).toSet();

  @override
  Future<void> save(Set<String> ids) => prefs.setStringList(_key, ids.toList());
}
