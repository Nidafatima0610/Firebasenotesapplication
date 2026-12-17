import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/features/auth/controllers/auth_controller.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/logout_confirmation_dialog.dart';
import 'package:firebase_notes_application/widgets/noteflow_button.dart';
import 'package:firebase_notes_application/widgets/noteflow_text_field.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:firebase_notes_application/widgets/sync_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// Displays authenticated user details, account metadata, editable display
/// name, and secure sign-out controls.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _seededName = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearFeedback();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .updateDisplayName(fullName: _nameController.text);
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showLogoutConfirmationDialog(context);
    if (!confirmed || !mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(currentUserProfileProvider);
    final liveAuthUser = ref.watch(authStateProvider).value;
    final authUser = liveAuthUser ?? userAsync.value;
    final notesCount = ref.watch(notesStreamProvider).value?.length ?? 0;
    final actionState = ref.watch(authControllerProvider);

    if (authUser != null && !_seededName) {
      _nameController.text = authUser.displayName;
      _seededName = true;
    }

    final dateFormatter = DateFormat('MMM d, y • h:mm a');
    final createdText = authUser?.createdAt != null
        ? dateFormatter.format(authUser!.createdAt!.toLocal())
        : 'Available after first sync';
    final updatedText = authUser?.updatedAt != null
        ? dateFormatter.format(authUser!.updatedAt!.toLocal())
        : 'Current session';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Profile'),
      ),
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: Responsive.pagePadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Wrap(
                          spacing: 18,
                          runSpacing: 16,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                authUser?.initials ?? 'N',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authUser?.displayName ?? 'NoteFlow Member',
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    authUser?.email ?? '',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  const SyncStatusChip(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Personal Details',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Update how your name appears across NoteFlow.',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 18),
                              if (actionState.errorMessage != null) ...[
                                StatusBanner(
                                  tone: BannerTone.error,
                                  message: actionState.errorMessage!,
                                  onDismiss: () => ref
                                      .read(authControllerProvider.notifier)
                                      .clearFeedback(),
                                ),
                                const SizedBox(height: 16),
                              ] else if (actionState.successMessage !=
                                  null) ...[
                                StatusBanner(
                                  tone: BannerTone.success,
                                  message: actionState.successMessage!,
                                  onDismiss: () => ref
                                      .read(authControllerProvider.notifier)
                                      .clearFeedback(),
                                ),
                                const SizedBox(height: 16),
                              ],
                              NoteFlowTextField(
                                controller: _nameController,
                                label: 'Display name',
                                hint: 'Your full name',
                                prefixIcon: Icons.person_outline_rounded,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                enabled: !actionState.isLoading,
                                validator: AuthValidators.validateFullName,
                                onChanged: (_) => ref
                                    .read(authControllerProvider.notifier)
                                    .clearFeedback(),
                                onFieldSubmitted: (_) => _saveName(),
                              ),
                              const SizedBox(height: 18),
                              NoteFlowButton(
                                label: 'Update Name',
                                icon: Icons.check_rounded,
                                isLoading: actionState.isLoading,
                                onPressed: _saveName,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Account Information',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 14),
                            _AccountDetailRow(
                              icon: Icons.badge_outlined,
                              label: 'Account ID',
                              value: authUser?.uid ?? 'Unavailable',
                            ),
                            const Divider(height: 24),
                            _AccountDetailRow(
                              icon: Icons.description_outlined,
                              label: 'Total Synced Notes',
                              value:
                                  '$notesCount ${notesCount == 1 ? 'note' : 'notes'}',
                            ),
                            const Divider(height: 24),
                            _AccountDetailRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Member Since',
                              value: createdText,
                            ),
                            const Divider(height: 24),
                            _AccountDetailRow(
                              icon: Icons.history_rounded,
                              label: 'Last Activity',
                              value: updatedText,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(
                          color: theme.colorScheme.error.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      onPressed: actionState.isLoading ? null : _confirmSignOut,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountDetailRow extends StatelessWidget {
  const _AccountDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }
}
