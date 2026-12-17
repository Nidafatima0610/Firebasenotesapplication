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

/// Email and password sign-in screen backed by Firebase Authentication.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearFeedback();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);

    return AuthCardShell(
      headerIcon: Icons.lock_open_rounded,
      title: 'Welcome back',
      subtitle: 'Sign in to access your NoteFlow workspace across devices.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('New to NoteFlow?', style: theme.textTheme.bodyMedium),
          TextButton(
            onPressed: authState.isLoading
                ? null
                : () {
                    ref.read(authControllerProvider.notifier).clearFeedback();
                    context.go(AppRoutes.register);
                  },
            child: const Text('Create account'),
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
                controller: _emailController,
                label: 'Email address',
                hint: 'you@example.com',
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
                hint: 'Enter your password',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !authState.isLoading,
                validator: AuthValidators.validateLoginPassword,
                onChanged: (_) =>
                    ref.read(authControllerProvider.notifier).clearFeedback(),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 15,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Session stays signed in',
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: authState.isLoading
                        ? null
                        : () {
                            ref
                                .read(authControllerProvider.notifier)
                                .clearFeedback();
                            context.push(AppRoutes.forgotPassword);
                          },
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              NoteFlowButton(
                label: 'Sign In',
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
