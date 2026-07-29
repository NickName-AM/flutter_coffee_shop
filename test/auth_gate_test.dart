import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/auth/auth_gate.dart';
import 'package:flutter_coffee_shop/features/auth/sign_in_page.dart';
import 'package:flutter_coffee_shop/features/auth/welcome_page.dart';
import 'package:flutter_coffee_shop/features/shell/main_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/auth_seed.dart';

Future<void> pumpGate(WidgetTester tester, SharedPreferences prefs) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: AuthGate()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first run shows the welcome screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpGate(tester, await SharedPreferences.getInstance());

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    // Dismissing onboarding hands the root over to the sign-in screen.
    final signInLink = find.text('I already have an account');
    await tester.ensureVisible(signInLink);
    await tester.pumpAndSettle();
    await tester.tap(signInLink);
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('signed-out returning user lands on sign in', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_onboarding_v1': true});
    await pumpGate(tester, await SharedPreferences.getInstance());

    expect(find.byType(SignInPage), findsOneWidget);

    // Inline validation, never a dialog.
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a seeded session boots straight into the shell', (
    tester,
  ) async {
    await pumpGate(tester, await signedInPrefs());

    expect(find.byType(MainPage), findsOneWidget);
    expect(find.byType(SignInPage), findsNothing);
  });
}
