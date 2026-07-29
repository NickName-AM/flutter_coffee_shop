import 'dart:convert';
import 'dart:math';

import 'package:flutter_coffee_shop/models/auth_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown for every expected, user-facing auth failure. [message] is safe to
/// render straight into the UI.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}

abstract interface class AuthRepository {
  AuthUser? currentUser();
  bool hasSeenOnboarding();
  Future<void> setSeenOnboarding();
  Future<AuthUser> signIn({required String email, required String password});
  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> requestPasswordReset(String email);
}

/// Local-only account store. Accounts and the active session live in
/// shared_preferences; a real backend slots in by swapping this class out.
class SharedPrefsAuthRepository implements AuthRepository {
  static const _usersKey = 'auth_users_v1';
  static const _sessionKey = 'auth_session_v1';
  static const _onboardingKey = 'auth_onboarding_v1';

  /// Minimum accepted password length.
  static const minPasswordLength = 6;

  /// Artificial latency so loading states are actually visible locally.
  static const _latency = Duration(milliseconds: 600);

  final SharedPreferences prefs;

  SharedPrefsAuthRepository(this.prefs);

  @override
  AuthUser? currentUser() {
    final id = prefs.getString(_sessionKey);
    if (id == null) return null;
    final matches = _records().where((r) => r['id'] == id);
    if (matches.isEmpty) return null;
    return AuthUser.fromJson(matches.first);
  }

  @override
  bool hasSeenOnboarding() => prefs.getBool(_onboardingKey) ?? false;

  @override
  Future<void> setSeenOnboarding() => prefs.setBool(_onboardingKey, true);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);

    final normalized = _normalizeEmail(email);
    final matches = _records().where(
      (r) => _normalizeEmail(r['email'] as String? ?? '') == normalized,
    );

    if (matches.isEmpty) {
      throw const AuthException('No account found for that email');
    }
    final record = matches.first;
    final salt = record['salt'] as String? ?? '';
    if (record['hash'] != _digest(password, salt)) {
      throw const AuthException('Incorrect password — try again');
    }

    await prefs.setString(_sessionKey, record['id'] as String);
    return AuthUser.fromJson(record);
  }

  @override
  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);

    final normalized = _normalizeEmail(email);
    if (password.length < minPasswordLength) {
      throw const AuthException(
        'Password must be at least $minPasswordLength characters',
      );
    }

    final records = _records();
    final taken = records.any(
      (r) => _normalizeEmail(r['email'] as String? ?? '') == normalized,
    );
    if (taken) {
      throw const AuthException('That email is already registered');
    }

    final salt = _newSalt();
    final user = AuthUser(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
    );

    records.add({...user.toJson(), 'salt': salt, 'hash': _digest(password, salt)});
    await prefs.setString(_usersKey, jsonEncode(records));
    await prefs.setString(_sessionKey, user.id);
    return user;
  }

  @override
  Future<void> signOut() => prefs.remove(_sessionKey);

  @override
  Future<void> requestPasswordReset(String email) async {
    await Future<void>.delayed(_latency);

    final normalized = _normalizeEmail(email);
    final known = _records().any(
      (r) => _normalizeEmail(r['email'] as String? ?? '') == normalized,
    );
    if (!known) {
      throw const AuthException('No account found for that email');
    }
    // TODO: replaced by real backend auth — a live backend sends the email.
  }

  List<Map<String, dynamic>> _records() {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static String _newSalt() {
    final random = Random();
    return base64Url.encode(
      List<int>.generate(12, (_) => random.nextInt(256)),
    );
  }

  /// TODO: replaced by real backend auth.
  /// Deliberately NOT a real password hash — it only guarantees the raw
  /// password never lands on disk. A backend will own credentials later.
  static String _digest(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    final acc = List<int>.generate(16, (i) => (i * 37 + 11) & 0xff);

    for (var i = 0; i < bytes.length; i++) {
      final j = i % acc.length;
      acc[j] = ((acc[j] ^ bytes[i]) * 131 + i) & 0xff;
    }
    // Diffusion rounds so one changed byte moves the whole digest.
    for (var round = 0; round < 3; round++) {
      for (var i = 0; i < acc.length; i++) {
        acc[i] = ((acc[i] + acc[(i + 7) % acc.length]) * 61 + round) & 0xff;
      }
    }
    return base64Encode(acc);
  }
}
