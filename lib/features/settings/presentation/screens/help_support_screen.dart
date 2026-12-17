import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/utils/responsive.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/widgets/gradient_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Interactive Help & Support guide with FAQs and troubleshooting guidance.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<({String question, String answer})> _faqs = [
    (
      question: 'How does cloud synchronization work?',
      answer: 'When Firebase is configured and you are signed in, NoteFlow streams changes directly from Cloud Firestore under your personal user record. Edits and deletions reflect automatically.',
    ),
    (
      question: 'What happens if I leave the editor before saving a new note?',
      answer: 'NoteFlow automatically saves your new-note draft locally for your signed-in account. When you reopen New Note, your draft is restored so you never lose work.',
    ),
    (
      question: 'How do I reset a forgotten password?',
      answer: 'On the Login screen, tap "Forgot password?", enter your registered email address, and follow the recovery link sent by Firebase Authentication.',
    ),
    (
      question: 'Are my notes visible to anyone else?',
      answer: 'No. Notes are stored under users/{userId}/notes/{noteId} and protected by Firestore security rules requiring an authenticated user whose UID matches the document path.',
    ),
    (
      question: 'Why does NoteFlow use image URLs instead of file uploads?',
      answer: 'To keep NoteFlow 100% free on the Firebase Spark plan without requiring paid Blaze billing for Cloud Storage buckets, you can attach any https:// image URL directly inside the note editor.',
    ),
  ];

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
        title: const Text('Help & Support'),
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.support_agent_rounded,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Need assistance?',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Browse common answers below or reach out to ${AppConstants.supportEmail} for account and sync support.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Frequently Asked Questions',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    for (final item in _faqs) ...[
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 6,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            18,
                          ),
                          title: Text(
                            item.question,
                            style: theme.textTheme.titleSmall,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item.answer,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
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
