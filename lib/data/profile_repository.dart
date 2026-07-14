import 'dart:convert';

import 'package:flutter_coffee_shop/models/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ProfileRepository {
  UserProfile load();
  Future<void> save(UserProfile profile);
}

class SharedPrefsProfileRepository implements ProfileRepository {
  static const _key = 'profile_v1';

  final SharedPreferences prefs;

  SharedPrefsProfileRepository(this.prefs);

  @override
  UserProfile load() {
    final raw = prefs.getString(_key);
    if (raw == null) return UserProfile.defaultProfile;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return UserProfile.defaultProfile;
    }
  }

  @override
  Future<void> save(UserProfile profile) =>
      prefs.setString(_key, jsonEncode(profile.toJson()));
}
