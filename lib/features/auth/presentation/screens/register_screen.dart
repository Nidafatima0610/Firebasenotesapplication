import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/features/auth/controllers/auth_controller.dart';
import 'package:firebase_notes_application/features/auth/presentation/widgets/firebase_setup_notice.dart';
import 'package:firebase_notes_application/features/auth/presentation/widgets/password_strength_indicator.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/auth_card_shell.dart';
import 'package:firebase_notes_application/widgets/noteflow_button.dart';
import 'package:firebase_notes_application/widgets/noteflow_text_field.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Registration screen creating a Firebase Auth user and Firestore profile.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  String _passwordDraft = '';

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearFeedback();
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _fullNameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);

    return AuthCardShell(
      headerIcon: Icons.person_add_alt_1_rounded,
      title: 'Create your space',
      subtitle: 'Set up your NoteFlow account to keep every note in sync.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Already have an account?', style: theme.textTheme.bodyMedium),
          TextButton(
            onPressed: authState.isLoading
                ? null
                : () {
                    ref.read(authControllerProvider.notifier).clearFeedback();
                    context.go(AppRoutes.login);
                  },
            child: const Text('Sign in'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FirebaseSetupNotice(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: authState.errorMessage != null
                    ? Padding(
                        key: ValueKey(authState.errorMessage),
                        padding: const EdgeInsets.only(bottom: 18),
                        child: StatusBanner(
                          tone: BannerTone.error,
                          message: authState.errorMessage!,
                          onDismiss: () => ref
                              .read(authControllerProvider.notifier)
                              .clearFeedback(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              NoteFlowTextField(
                controller: _fullNameController,
                label: 'Full name',
                hint: 'Alex Rivera',
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                enabled: !authState.isLoading,
                validator: AuthValidators.validateFullName,
                onChanged: (_) =>
                    ref.read(authControllerProvider.notifier).clearFeedback(),
              ),
              const SizedBox(height: 16),
              NoteFlowTextField(
                controller: _emailController,
                label: 'Email address',
                hint: 'alex@example.com',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                enabled: !authState.isLoading,
                validator: AuthValidators.validateEmail,
                onChanged: (_) =>
                    ref.read(authControllerProvider.notifier).clearFeedback(),
              ),
              const SizedBox(height: 16),
              NoteFlowTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Minimum 8 characters with letters & numbers',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !authState.isLoading,
                validator: AuthValidators.validateNewPassword,
                onChanged: (value) {
                  setState(() => _passwordDraft = value);
                  ref.read(authControllerProvider.notifier).clearFeedback();
                },
              ),
              PasswordStrengthIndicator(password: _passwordDraft),
              const SizedBox(height: 16),
              NoteFlowTextField(
                controller: _confirmPasswordController,
                label: 'Confirm password',
                hint: 'Re-enter your password',
                prefixIcon: Icons.verified_outlined,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !authState.isLoading,
                validator: (value) => AuthValidators.validateConfirmPassword(
                  value,
                  _passwordController.text,
                ),
                onChanged: (_) =>
                    ref.read(authControllerProvider.notifier).clearFeedback(),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 22),
              NoteFlowButton(
                label: 'Create Account',
                icon: Icons.arrow_forward_rounded,
                isLoading: authState.isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
