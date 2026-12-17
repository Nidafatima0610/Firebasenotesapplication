import 'package:flutter/material.dart';

/// Dismissible confirmation dialog preventing accidental user sign-out.
Future<bool> showLogoutConfirmationDialog(BuildContext context) async {
  final theme = Theme.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.logout_rounded,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: const Text('Sign out of NoteFlow?'),
        content: Text(
          'Your synced notes remain safely stored in Cloud Firestore and will reload automatically the next time you sign in.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay Signed In'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(108, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
