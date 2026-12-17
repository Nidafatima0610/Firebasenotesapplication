import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/providers/theme_provider.dart';
import 'package:firebase_notes_application/routing/app_router.dart';
import 'package:firebase_notes_application/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root Material 3 application widget configured with GoRouter and Riverpod.
class NoteFlowApp extends ConsumerWidget {
  const NoteFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
