import 'package:firebase_notes_application/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:firebase_notes_application/features/auth/presentation/screens/login_screen.dart';
import 'package:firebase_notes_application/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:firebase_notes_application/features/auth/presentation/screens/register_screen.dart';
import 'package:firebase_notes_application/features/auth/presentation/screens/splash_screen.dart';
import 'package:firebase_notes_application/features/home/presentation/screens/home_screen.dart';
import 'package:firebase_notes_application/features/notes/presentation/screens/note_editor_screen.dart';
import 'package:firebase_notes_application/features/profile/presentation/screens/profile_screen.dart';
import 'package:firebase_notes_application/features/settings/presentation/screens/about_screen.dart';
import 'package:firebase_notes_application/features/settings/presentation/screens/help_support_screen.dart';
import 'package:firebase_notes_application/features/settings/presentation/screens/settings_screen.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/onboarding_provider.dart';
import 'package:firebase_notes_application/providers/splash_provider.dart';
import 'package:firebase_notes_application/routing/app_routes.dart';
import 'package:firebase_notes_application/routing/router_refresh_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final splashCompleted = ref.read(splashCompletedProvider);
      final onboardingCompleted = ref.read(onboardingCompletedProvider);
      final authState = ref.read(authStateProvider);

      if (!splashCompleted || authState.isLoading) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final user = authState.value;

      if (user != null) {
        final isLeavingAuthFlow =
            location == AppRoutes.splash ||
            location == AppRoutes.onboarding ||
            AppRoutes.publicAuthRoutes.contains(location);
        if (isLeavingAuthFlow) {
          return AppRoutes.home;
        }
        return null;
      }

      if (!onboardingCompleted) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (AppRoutes.publicAuthRoutes.contains(location)) {
        return null;
      }

      return AppRoutes.login;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.newNote,
        name: 'newNote',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const NoteEditorScreen()),
      ),
      GoRoute(
        path: AppRoutes.editNote,
        name: 'editNote',
        pageBuilder: (context, state) {
          final noteId = state.pathParameters['noteId'];
          final initialNote = state.extra is Note ? state.extra as Note : null;
          return _fadeSlidePage(
            state: state,
            child: NoteEditorScreen(noteId: noteId, initialNote: initialNote),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const SettingsScreen()),
      ),
      GoRoute(
        path: AppRoutes.about,
        name: 'about',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const AboutScreen()),
      ),
      GoRoute(
        path: AppRoutes.help,
        name: 'help',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state: state, child: const HelpSupportScreen()),
      ),
    ],
  );
});

CustomTransitionPage<void> _fadeSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
