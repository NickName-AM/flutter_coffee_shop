import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/features/auth/auth_validators.dart';
import 'package:flutter_coffee_shop/features/auth/forgot_password_page.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/auth/sign_up_page.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_error_banner.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignInPage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const SignInPage());

  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _emailError = isValidEmail(email) ? null : 'Enter a valid email address';
      _passwordError = password.isEmpty ? 'Enter your password' : null;
    });
    return _emailError == null && _passwordError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;

    final navigator = Navigator.of(context);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    // The gate swaps the root to MainPage; drop any pushed auth routes.
    if (ok && navigator.canPop()) navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Navigator.of(context).canPop())
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppPallete.outline,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        color: AppPallete.ink,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              Text(
                'Welcome back',
                style: textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to pick up where you left off.',
                style: textTheme.bodyMedium!.copyWith(
                  color: AppPallete.textSecondary,
                ),
              ),
              const SizedBox(height: 26),
              AuthErrorBanner(message: auth.error),
              AuthTextField(
                controller: _emailController,
                label: 'Email',
                hintText: 'you@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                errorText: _emailError,
                autofillHint: AutofillHints.email,
                onChanged: (_) => _clearErrors(),
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _passwordController,
                label: 'Password',
                hintText: 'Your password',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                errorText: _passwordError,
                autofillHint: AutofillHints.password,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _submit(),
                suffix: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: AppPallete.mediumGrey,
                  ),
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () =>
                      Navigator.push(context, ForgotPasswordPage.route()),
                  child: Text(
                    'Forgot password?',
                    style: textTheme.labelLarge!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppPallete.onYellow,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AuthPrimaryButton(
                label: 'Sign in',
                loading: auth.loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account?",
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.push(context, SignUpPage.route()),
                    child: Text(
                      'Sign up',
                      style: textTheme.labelLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppPallete.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearErrors() {
    if (ref.read(authControllerProvider).error != null) {
      ref.read(authControllerProvider.notifier).clearError();
    }
    if (_emailError != null || _passwordError != null) {
      setState(() {
        _emailError = null;
        _passwordError = null;
      });
    }
  }
}
