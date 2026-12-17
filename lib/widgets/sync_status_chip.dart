import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Theme-aware chip communicating real-time Cloud Firestore & Firebase status.
class SyncStatusChip extends ConsumerWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final firebaseStatus = ref.watch(firebaseInitStatusProvider);
    final notesAsync = ref.watch(notesStreamProvider);

    final (
      IconData icon,
      String label,
      Color bg,
      Color fg,
    ) = !firebaseStatus.isInitialized
        ? (
            Icons.cloud_off_rounded,
            'Setup Pending',
            isDark
                ? AppColors.warningContainerDark
                : AppColors.warningContainerLight,
            isDark ? AppColors.warningDark : AppColors.warningLight,
          )
        : notesAsync.hasError
        ? (
            Icons.sync_problem_rounded,
            'Sync Issue',
            isDark
                ? AppColors.errorContainerDark
                : AppColors.errorContainerLight,
            isDark ? AppColors.errorDark : AppColors.errorLight,
          )
        : notesAsync.isLoading
        ? (
            Icons.sync_rounded,
            'Syncing...',
            theme.colorScheme.secondaryContainer,
            theme.colorScheme.onSecondaryContainer,
          )
        : (
            Icons.cloud_done_rounded,
            'In Sync',
            isDark
                ? AppColors.successContainerDark
                : AppColors.successContainerLight,
            isDark ? AppColors.successDark : AppColors.successLight,
          );

    return Tooltip(
      message: !firebaseStatus.isInitialized
          ? 'Run flutterfire configure to connect live Firebase sync'
          : notesAsync.hasError
          ? 'Cloud Firestore synchronization encountered an error'
          : 'Connected to Firebase Authentication and Cloud Firestore',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: fg.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
