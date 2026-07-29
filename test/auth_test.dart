import 'package:flutter_coffee_shop/data/auth_repository.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _name = 'Barista Abik';
const _email = 'Barista@Kaffe.app';
const _password = 'beans1234';

Future<SharedPreferences> emptyPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

ProviderContainer containerFor(SharedPreferences prefs) {
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('sign up, sign out, then sign in again succeeds', () async {
    final container = containerFor(await emptyPrefs());
    final auth = container.read(authControllerProvider.notifier);

    expect(container.read(authControllerProvider).isSignedIn, isFalse);

    expect(
      await auth.signUp(name: _name, email: _email, password: _password),
      isTrue,
    );
    final state = container.read(authControllerProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.error, isNull);
    expect(state.loading, isFalse);
    expect(state.user!.name, _name);
    // Emails are normalized on the way in.
    expect(state.user!.email, 'barista@kaffe.app');
    // The profile picked up the signed-in identity.
    expect(container.read(profileProvider).name, _name);
    expect(container.read(profileProvider).email, 'barista@kaffe.app');

    await auth.signOut();
    expect(container.read(authControllerProvider).isSignedIn, isFalse);
    expect(container.read(authControllerProvider).user, isNull);

    expect(
      await auth.signIn(email: _email, password: _password),
      isTrue,
    );
    expect(container.read(authControllerProvider).isSignedIn, isTrue);
  });

  test('wrong password fails with a user-facing error message', () async {
    final container = containerFor(await emptyPrefs());
    final auth = container.read(authControllerProvider.notifier);

    await auth.signUp(name: _name, email: _email, password: _password);
    await auth.signOut();

    expect(await auth.signIn(email: _email, password: 'wrongpass'), isFalse);

    final state = container.read(authControllerProvider);
    expect(state.isSignedIn, isFalse);
    expect(state.loading, isFalse);
    expect(state.error, 'Incorrect password — try again');

    auth.clearError();
    expect(container.read(authControllerProvider).error, isNull);
  });

  test('unknown email fails on sign in', () async {
    final container = containerFor(await emptyPrefs());
    final auth = container.read(authControllerProvider.notifier);

    expect(await auth.signIn(email: 'nobody@kaffe.app', password: 'x'), isFalse);
    expect(
      container.read(authControllerProvider).error,
      'No account found for that email',
    );
  });

  test('signing up an already-registered email fails', () async {
    final container = containerFor(await emptyPrefs());
    final auth = container.read(authControllerProvider.notifier);

    await auth.signUp(name: _name, email: _email, password: _password);
    await auth.signOut();

    // Same address, different casing/whitespace — still taken.
    expect(
      await auth.signUp(
        name: 'Someone Else',
        email: '  barista@kaffe.app ',
        password: 'otherpass',
      ),
      isFalse,
    );
    expect(
      container.read(authControllerProvider).error,
      'That email is already registered',
    );
    expect(container.read(authControllerProvider).isSignedIn, isFalse);
  });

  test('weak passwords are rejected at sign up', () async {
    final container = containerFor(await emptyPrefs());

    expect(
      await container
          .read(authControllerProvider.notifier)
          .signUp(name: _name, email: _email, password: 'abc'),
      isFalse,
    );
    expect(
      container.read(authControllerProvider).error,
      contains('at least 6 characters'),
    );
  });

  test('the raw password is never written to storage', () async {
    final prefs = await emptyPrefs();
    final container = containerFor(prefs);

    await container
        .read(authControllerProvider.notifier)
        .signUp(name: _name, email: _email, password: _password);

    final stored = prefs.getString('auth_users_v1');
    expect(stored, isNotNull);
    expect(stored, isNot(contains(_password)));
  });

  test('the session survives a repository re-read', () async {
    final prefs = await emptyPrefs();

    final first = containerFor(prefs);
    await first
        .read(authControllerProvider.notifier)
        .signUp(name: _name, email: _email, password: _password);
    final signedUp = first.read(authControllerProvider).user;

    // A fresh container reads the same prefs through a brand new repository.
    final second = containerFor(prefs);
    final restored = second.read(authControllerProvider);
    expect(restored.isSignedIn, isTrue);
    expect(restored.user, signedUp);

    // And a bare repository instance agrees.
    expect(SharedPrefsAuthRepository(prefs).currentUser(), signedUp);

    // Signing out clears it for the next read.
    await second.read(authControllerProvider.notifier).signOut();
    expect(SharedPrefsAuthRepository(prefs).currentUser(), isNull);
  });

  test('onboarding flag persists once marked seen', () async {
    final prefs = await emptyPrefs();
    final container = containerFor(prefs);

    expect(container.read(onboardingSeenProvider), isFalse);
    await container.read(onboardingSeenProvider.notifier).markSeen();
    expect(container.read(onboardingSeenProvider), isTrue);
    expect(SharedPrefsAuthRepository(prefs).hasSeenOnboarding(), isTrue);
  });

  test('AuthException carries a user-facing message', () {
    const exception = AuthException('Nope');
    expect(exception.message, 'Nope');
    expect(exception.toString(), contains('Nope'));
  });
}
