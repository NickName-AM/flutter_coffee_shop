import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Seeds a signed-in session straight into shared_preferences so `AuthGate`
/// boots into `MainPage` instead of the welcome/sign-in flow.
///
/// Writing the keys directly (rather than going through
/// `SharedPrefsAuthRepository.signUp`) keeps the helper synchronous-friendly:
/// the repository adds a deliberate ~600ms delay that would stall widget
/// tests running under fake async.
///
/// Keys mirror `SharedPrefsAuthRepository`.
const seedUserId = 'usr_test';
const seedUserName = 'Abik';
const seedUserEmail = 'maharjanebik061@gmail.com';

Map<String, Object> signedInPrefsValues() => {
  'auth_onboarding_v1': true,
  'auth_session_v1': seedUserId,
  'auth_users_v1': jsonEncode([
    {
      'id': seedUserId,
      'name': seedUserName,
      'email': seedUserEmail,
      // Placeholder credential material — these tests never sign in by hand.
      'salt': 'test-salt',
      'hash': 'test-hash',
    },
  ]),
};

/// Mock-prefs variant for `flutter_test` widget tests.
Future<SharedPreferences> signedInPrefs([
  Map<String, Object> extra = const {},
]) async {
  SharedPreferences.setMockInitialValues({...signedInPrefsValues(), ...extra});
  return SharedPreferences.getInstance();
}

/// Real-prefs variant for `integration_test`, which boots the actual app.
Future<void> seedSignedInSession() async {
  final prefs = await SharedPreferences.getInstance();
  for (final entry in signedInPrefsValues().entries) {
    final value = entry.value;
    if (value is bool) {
      await prefs.setBool(entry.key, value);
    } else {
      await prefs.setString(entry.key, value as String);
    }
  }
}
