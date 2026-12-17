import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/features/auth/controllers/auth_controller.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/providers/theme_provider.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/logout_confirmation_dialog.dart';
import 'package:firebase_notes_application/widgets/sync_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Application settings screen managing persisted theme mode, notes layout
/// defaults, sync inspection, and navigation to Profile, About, and Help.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showLogoutConfirmationDialog(context);
    if (!confirmed || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isGrid = ref.watch(notesGridLayoutProvider);
    final firebaseStatus = ref.watch(firebaseInitStatusProvider);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Settings'),
      ),
      body: GradientBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: Responsive.pagePadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Appearance',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Choose how NoteFlow looks across all screens.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system,
                                  icon: Icon(Icons.brightness_auto_outlined),
                                  label: Text('System'),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  icon: Icon(Icons.light_mode_outlined),
                                  label: Text('Light'),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  icon: Icon(Icons.dark_mode_outlined),
                                  label: Text('Dark'),
                                ),
                              ],
                              selected: <ThemeMode>{themeMode},
                              onSelectionChanged: (selection) {
                                ref
                                    .read(themeModeProvider.notifier)
                                    .setThemeMode(selection.first);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Text(
                                'Workspace & Sync',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            SwitchListTile(
                              secondary: Icon(
                                isGrid
                                    ? Icons.grid_view_rounded
                                    : Icons.view_agenda_outlined,
                                color: theme.colorScheme.primary,
                              ),
                              title: const Text('Grid layout on dashboard'),
                              subtitle: Text(
                                isGrid
                                    ? 'Notes appear in responsive multi-column cards'
                                    : 'Notes appear in a single-column reading list',
                              ),
                              value: isGrid,
                              onChanged: (value) => ref
                                  .read(notesGridLayoutProvider.notifier)
                                  .setGrid(value),
                            ),
                            const Divider(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final compact = constraints.maxWidth < 400;
                                  final info = Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.cloud_sync_outlined,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Cloud Synchronization',
                                              style: theme.textTheme.titleSmall,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              firebaseStatus.isInitialized
                                                  ? 'Firebase Authentication & Cloud Firestore active'
                                                  : 'Run flutterfire configure to connect Firebase',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );

                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        info,
                                        const SizedBox(height: 10),
                                        const Padding(
                                          padding: EdgeInsets.only(left: 40),
                                          child: SyncStatusChip(),
                                        ),
                                      ],
                                    );
                                  }

                                  return Row(
                                    children: [
                                      Expanded(child: info),
                                      const SizedBox(width: 12),
                                      const SyncStatusChip(),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Text(
                                'Account & Support',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            ListTile(
                              leading: const Icon(Icons.person_outline_rounded),
                              title: const Text('Profile'),
                              subtitle: const Text(
                                'View account details and update your name',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push(AppRoutes.profile),
                            ),
                            const Divider(height: 4),
                            ListTile(
                              leading: const Icon(Icons.help_outline_rounded),
                              title: const Text('Help & Support'),
                              subtitle: const Text(
                                'FAQs, sync tips, and troubleshooting',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push(AppRoutes.help),
                            ),
                            const Divider(height: 4),
                            ListTile(
                              leading: const Icon(Icons.info_outline_rounded),
                              title: const Text('About NoteFlow'),
                              subtitle: const Text(
                                'Version, security model, and architecture',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push(AppRoutes.about),
                            ),
                            const Divider(height: 4),
                            ListTile(
                              leading: Icon(
                                Icons.logout_rounded,
                                color: theme.colorScheme.error,
                              ),
                              title: Text(
                                'Sign Out',
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: isSigningOut
                                  ? null
                                  : () => _confirmSignOut(context, ref),
                            ),
                          ],
                        ),
                      ),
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
