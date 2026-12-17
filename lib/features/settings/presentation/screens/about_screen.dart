import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:firebase_notes_application/widgets/noteflow_logo.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Displays NoteFlow product identity, version, privacy posture, and tech stack.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('About NoteFlow'),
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
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            const NoteFlowLogo(
                              size: 64,
                              showWordmark: true,
                              showTagline: true,
                              center: true,
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Version ${AppConstants.appVersion}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'NoteFlow is a calm, responsive personal notes workspace built with Flutter, Material 3, Riverpod, GoRouter, Firebase Authentication, and Cloud Firestore.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _AboutHighlightCard(
                      icon: Icons.security_rounded,
                      title: 'Private User-Scoped Storage',
                      description: 'Every note lives inside users/{userId}/notes/{noteId} and is protected by Firebase Authentication and Cloud Firestore security rules so no user can read or modify another user’s notes.',
                    ),
                    const SizedBox(height: 14),
                    const _AboutHighlightCard(
                      icon: Icons.bolt_rounded,
                      title: 'Real-Time Sync & Draft Safety',
                      description: 'Changes stream instantaneously across your active sessions, while unsaved new-note drafts are preserved locally on your device until published or discarded.',
                    ),
                    const SizedBox(height: 14),
                    const _AboutHighlightCard(
                      icon: Icons.palette_outlined,
                      title: 'Thoughtful Light & Dark Modes',
                      description: 'Crafted around an indigo, violet, and soft lavender palette with full Material 3 contrast across mobile, tablet, and desktop layouts.',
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

class _AboutHighlightCard extends StatelessWidget {
  const _AboutHighlightCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
