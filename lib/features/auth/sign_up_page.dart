import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/data/auth_repository.dart';
import 'package:flutter_coffee_shop/features/auth/auth_validators.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_error_banner.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpPage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const SignUpPage());

  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  bool _obscure = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _validate() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _nameError = name.length < 2 ? 'Tell us what to call you' : null;
      _emailError = isValidEmail(email) ? null : 'Enter a valid email address';
      _passwordError =
          password.length < SharedPrefsAuthRepository.minPasswordLength
          ? 'Use at least ${SharedPrefsAuthRepository.minPasswordLength} characters'
          : null;
      _confirmError = _confirmController.text == password
          ? null
          : "Passwords don't match";
    });

    return _nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;

    final navigator = Navigator.of(context);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    // The gate swaps the root to MainPage; drop any pushed auth routes.
    if (ok && navigator.canPop()) navigator.popUntil((route) => route.isFirst);
  }

  void _clearErrors() {
    if (ref.read(authControllerProvider).error != null) {
      ref.read(authControllerProvider.notifier).clearError();
    }
    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmError != null) {
      setState(() {
        _nameError = null;
        _emailError = null;
        _passwordError = null;
        _confirmError = null;
      });
    }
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
                'Create your account',
                style: textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Start earning stars from your very first cup.',
                style: textTheme.bodyMedium!.copyWith(
                  color: AppPallete.textSecondary,
                ),
              ),
              const SizedBox(height: 26),
              AuthErrorBanner(message: auth.error),
              AuthTextField(
                controller: _nameController,
                label: 'Name',
                hintText: 'Your name',
                icon: Icons.person_outline_rounded,
                errorText: _nameError,
                autofillHint: AutofillHints.name,
                onChanged: (_) => _clearErrors(),
              ),
              const SizedBox(height: 16),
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
                hintText: 'At least '
                    '${SharedPrefsAuthRepository.minPasswordLength} characters',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                errorText: _passwordError,
                autofillHint: AutofillHints.newPassword,
                onChanged: (_) => _clearErrors(),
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
              const SizedBox(height: 16),
              AuthTextField(
                controller: _confirmController,
                label: 'Confirm password',
                hintText: 'Repeat your password',
                icon: Icons.lock_reset_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                errorText: _confirmError,
                onChanged: (_) => _clearErrors(),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              _TermsCheckbox(
                value: _acceptedTerms,
                onChanged: (value) => setState(() => _acceptedTerms = value),
              ),
              const SizedBox(height: 18),
              AuthPrimaryButton(
                label: 'Create account',
                loading: auth.loading,
                onPressed: _acceptedTerms ? _submit : null,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: textTheme.bodySmall!.copyWith(
                      color: AppPallete.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      'Sign in',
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
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _TermsCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value ? AppPallete.ink : AppPallete.white,
              border: Border.all(
                color: value ? AppPallete.ink : AppPallete.outline,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: value
                ? const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: AppPallete.white,
                  )
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'I agree to the Kaffe Terms of Service and Privacy Policy.',
              style: textTheme.bodySmall!.copyWith(
                color: AppPallete.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
