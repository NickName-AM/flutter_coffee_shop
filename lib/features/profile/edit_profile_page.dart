import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/core/widgets/screen_header.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bundled images the user can pick as an avatar. No image_picker dependency —
/// the shop ships a small set of house artwork instead.
const List<String> avatarChoices = [
  'assets/images/profile.jpg',
  'assets/images/frap_caramel.png',
  'assets/images/frap_choco.png',
  'assets/images/frap_strawberry.png',
];

class EditProfilePage extends ConsumerStatefulWidget {
  static Route route() =>
      MaterialPageRoute(builder: (context) => const EditProfilePage());

  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late String _avatarAsset;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
    _avatarAsset = profile.avatarAsset;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Enter your name';
    if (name.length < 2) return 'That looks too short';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    // Deliberately loose — just enough to catch typos at the counter.
    final looksLikeEmail = RegExp(r'^[^@\s]+@[^@\s.]+\.[^@\s]+$');
    if (!looksLikeEmail.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  Future<void> _pickAvatar() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppPallete.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a photo',
                style: Theme.of(sheetContext).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pick one of the house images.',
                style: Theme.of(sheetContext).textTheme.bodySmall!.copyWith(
                  color: AppPallete.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: avatarChoices.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final asset = avatarChoices[index];
                    final isSelected = asset == _avatarAsset;
                    return GestureDetector(
                      onTap: () => Navigator.pop(sheetContext, asset),
                      child: Container(
                        width: 84,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppPallete.ink
                                : AppPallete.outline,
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            asset,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                const ColoredBox(color: AppPallete.latteBeige),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (picked != null && mounted) setState(() => _avatarAsset = picked);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    ref
        .read(profileProvider.notifier)
        .update(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          avatarAsset: _avatarAsset,
        );

    Navigator.of(context).pop();
    showAppNotice(context, 'Profile updated');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScreenHeader(title: 'Edit profile'),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                width: 118,
                                height: 118,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppPallete.latteBeige,
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    _avatarAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stack) =>
                                        const Icon(
                                          Icons.person_rounded,
                                          size: 48,
                                          color: AppPallete.ink,
                                        ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppPallete.ink,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppPallete.white,
                                    width: 2.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.photo_camera_rounded,
                                  size: 17,
                                  color: AppPallete.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton(
                          onPressed: _pickAvatar,
                          child: Text(
                            'Change photo',
                            style: textTheme.labelLarge!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppPallete.onYellow,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel('NAME'),
                      _ProfileField(
                        controller: _nameController,
                        hintText: 'Your name',
                        icon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel('EMAIL'),
                      _ProfileField(
                        controller: _emailController,
                        hintText: 'you@example.com',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: _validateEmail,
                        onFieldSubmitted: (_) => _save(),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppPallete.rewardsBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 17,
                              color: AppPallete.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Your details stay on this device and are only '
                                'used for your Kaffe receipts.',
                                style: textTheme.bodySmall!.copyWith(
                                  color: AppPallete.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _save,
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppPallete.ink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Save changes',
                      style: textTheme.titleMedium!.copyWith(
                        color: AppPallete.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
          color: AppPallete.textMuted,
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;

  const _ProfileField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppPallete.textMuted,
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, size: 19, color: AppPallete.textSecondary),
        filled: true,
        fillColor: AppPallete.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPallete.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPallete.ink, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPallete.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPallete.danger, width: 1.5),
        ),
      ),
    );
  }
}
