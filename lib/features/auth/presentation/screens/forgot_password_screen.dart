import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/features/auth/controllers/auth_controller.dart';
import 'package:firebase_notes_application/features/auth/presentation/widgets/firebase_setup_notice.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/auth_card_shell.dart';
import 'package:firebase_notes_application/widgets/noteflow_button.dart';
import 'package:firebase_notes_application/widgets/noteflow_text_field.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Password recovery screen sending reset emails via Firebase Authentication.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearFeedback();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email: _emailController.text);
  }

  void _navigateBackToLogin() {
    ref.read(authControllerProvider.notifier).clearFeedback();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final hasSuccess = authState.successMessage != null;

    return AuthCardShell(
      headerIcon: Icons.mark_email_read_outlined,
      topAction: TextButton.icon(
        onPressed: authState.isLoading ? null : _navigateBackToLogin,
        icon: const Icon(Icons.arrow_back_rounded, size: 18),
        label: const Text('Back to sign in'),
      ),
      title: 'Reset your password',
      subtitle: 'Enter the email linked to your NoteFlow account and we will send a recovery link.',
      footer: Center(
        child: Text(
          'Check your spam folder if you do not see the email within a minute.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ),
      child: Form(
        key: _formKey,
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
                  : hasSuccess
                  ? Padding(
                      key: ValueKey(authState.successMessage),
                      padding: const EdgeInsets.only(bottom: 18),
                      child: StatusBanner(
                        tone: BannerTone.success,
                        title: 'Reset email sent',
                        message: authState.successMessage!,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            NoteFlowTextField(
              controller: _emailController,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              enabled: !authState.isLoading,
              validator: AuthValidators.validateEmail,
              onChanged: (_) =>
                  ref.read(authControllerProvider.notifier).clearFeedback(),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 22),
            NoteFlowButton(
              label: hasSuccess ? 'Resend Reset Link' : 'Send Reset Link',
              icon: Icons.send_rounded,
              isLoading: authState.isLoading,
              onPressed: _submit,
            ),
            if (hasSuccess) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _navigateBackToLogin,
                child: const Text('Return to Sign In'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
