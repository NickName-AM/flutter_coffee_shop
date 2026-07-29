import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/auth/sign_in_page.dart';
import 'package:flutter_coffee_shop/features/auth/welcome_page.dart';
import 'package:flutter_coffee_shop/features/shell/main_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Single root switch: welcome on first run, the auth flow while signed out,
/// the tab shell once signed in.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seenOnboarding = ref.watch(onboardingSeenProvider);
    final isSignedIn = ref.watch(
      authControllerProvider.select((state) => state.isSignedIn),
    );

    if (!seenOnboarding) return const WelcomePage();
    if (!isSignedIn) return const SignInPage();
    return const MainPage();
  }
}
