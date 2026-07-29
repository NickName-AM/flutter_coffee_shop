import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/features/auth/auth_validators.dart';
import 'package:flutter_coffee_shop/features/auth/providers/auth_provider.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_error_banner.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_primary_button.dart';
import 'package:flutter_coffee_shop/features/auth/widgets/auth_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const ForgotPasswordPage());

  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _emailController = TextEditingController();

  String? _emailError;
  String? _sentTo;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();

    setState(() {
      _emailError = isValidEmail(email) ? null : 'Enter a valid email address';
    });
    if (_emailError != null) return;

    // The overlay must be grabbed before the request's await gap.
    final overlay = Overlay.of(context, rootOverlay: true);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email);

    if (!ok || !mounted) return;
    setState(() => _sentTo = email);
    showAppNoticeIn(overlay, 'Reset link sent to $email');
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
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppPallete.outline, width: 1.5),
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
              if (_sentTo == null) ...[
                Text(
                  'Forgot password?',
                  style: textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Enter the email on your account and we'll send you a link "
                  'to set a new password.',
                  style: textTheme.bodyMedium!.copyWith(
                    color: AppPallete.textSecondary,
                    height: 1.5,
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
                  textInputAction: TextInputAction.done,
                  errorText: _emailError,
                  autofillHint: AutofillHints.email,
                  onChanged: (_) {
                    if (auth.error != null) {
                      ref.read(authControllerProvider.notifier).clearError();
                    }
                    if (_emailError != null) {
                      setState(() => _emailError = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                AuthPrimaryButton(
                  label: 'Send reset link',
                  loading: auth.loading,
                  onPressed: _submit,
                ),
              ] else
                _SentState(email: _sentTo!),
            ],
          ),
        ),
      ),
    );
  }
}

class _SentState extends StatelessWidget {
  final String email;

  const _SentState({required this.email});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
          decoration: BoxDecoration(
            color: AppPallete.latteBeige,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppPallete.ink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppPallete.bgYellow,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Check your inbox',
                style: textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent reset instructions to $email. The link is good for '
                '30 minutes — check your spam folder if it does not arrive.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall!.copyWith(
                  color: AppPallete.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AuthPrimaryButton(
          label: 'Back to sign in',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
