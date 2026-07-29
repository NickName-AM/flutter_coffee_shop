import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/auth/sign_up_page.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First-run brand screen. Dismissing it marks onboarding seen, which hands
/// control back to [AuthGate].
class WelcomePage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const WelcomePage());

  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _getStarted() async {
    final navigator = Navigator.of(context);
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    navigator.push(SignUpPage.route());
  }

  Future<void> _signIn() =>
      ref.read(onboardingSeenProvider.notifier).markSeen();

  Animation<double> _fade(double begin, double end) => CurvedAnimation(
    parent: _controller,
    curve: Interval(begin, end, curve: Curves.easeOutCubic),
  );

  Widget _entrance({
    required double begin,
    required double end,
    required Widget child,
  }) {
    final animation = _fade(begin, end);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _entrance(
                    begin: 0,
                    end: 0.55,
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppPallete.ink,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_cafe_rounded,
                            size: 19,
                            color: AppPallete.bgYellow,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Kaffe',
                          style: textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _entrance(
                    begin: 0.1,
                    end: 0.7,
                    child: Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: AppPallete.latteBeige,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 22,
                            left: 22,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppPallete.bgYellow,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Order ahead · skip the queue',
                                style: textTheme.labelSmall!.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppPallete.ink,
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 26),
                              child: Image.asset(
                                'assets/images/frap_caramel.png',
                                height: 224,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  _entrance(
                    begin: 0.25,
                    end: 0.85,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your coffee,\nready when you are.',
                          style: textTheme.headlineMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1.18,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Order ahead, earn stars on every cup, and pick it up '
                          'without waiting in line.',
                          style: textTheme.bodyMedium!.copyWith(
                            color: AppPallete.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _entrance(
                    begin: 0.4,
                    end: 1,
                    child: Column(
                      children: [
                        AuthPrimaryButton(
                          label: 'Get started',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _getStarted,
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _signIn,
                          child: Text(
                            'I already have an account',
                            style: textTheme.titleSmall!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppPallete.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
