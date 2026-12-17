import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/widgets/status_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Displays an informative notice when FlutterFire CLI configuration has not
/// yet been generated for this workspace.
class FirebaseSetupNotice extends ConsumerWidget {
  const FirebaseSetupNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initStatus = ref.watch(firebaseInitStatusProvider);
    if (initStatus.isInitialized) {
      return const SizedBox.shrink();
    }

    return const Padding(
      padding: EdgeInsets.only(bottom: 18),
      child: StatusBanner(
        tone: BannerTone.warning,
        title: 'Firebase setup required',
        message: 'Run "flutterfire configure" in your project root and enable Email/Password Authentication in the Firebase Console before signing in.',
      ),
    );
  }
}
