import 'dart:async';

import 'package:firebase_notes_application/app.dart';
import 'package:firebase_notes_application/core/firebase/firebase_initializer.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:firebase_notes_application/providers/splash_provider.dart';
import 'package:firebase_notes_application/services/auth_service.dart';
import 'package:firebase_notes_application/services/notes_firestore_service.dart';
import 'package:firebase_notes_application/services/user_firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ImmediateSplashNotifier extends SplashNotifier {
  @override
  bool build() => true;
}

class _FakeUserProfileService implements UserProfileService {
  final Map<String, AppUser> profiles = {};

  @override
  Future<AppUser?> fetchUserProfile(String uid) async => profiles[uid];

  @override
  Future<void> upsertUserProfile(AppUser user) async {
    profiles[user.uid] = user;
  }

  @override
  Stream<AppUser?> watchUserProfile(String uid) {
    return Stream<AppUser?>.value(profiles[uid]);
  }
}

class _FakeAuthService implements AuthService {
  _FakeAuthService(this._profileService, {AppUser? initialUser})
    : _currentUser = initialUser;

  final _FakeUserProfileService _profileService;
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<AppUser> updateDisplayName({required String fullName}) async {
    final updated = _currentUser!.copyWith(
      fullName: fullName.trim(),
      updatedAt: DateTime.now(),
    );
    await _profileService.upsertUserProfile(updated);
    _currentUser = updated;
    _controller.add(updated);
    return updated;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

class _FakeNotesService implements NotesService {
  @override
  Future<Note> createNote({
    required String userId,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {}

  @override
  Future<Note?> fetchNote({
    required String userId,
    required String noteId,
  }) async => null;

  @override
  Future<Note> updateNote({
    required String userId,
    required Note existingNote,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) => throw UnimplementedError();

  @override
  Stream<List<Note>> watchNotes(String userId) {
    final now = DateTime(2026, 12, 15, 9, 0);
    return Stream<List<Note>>.value([
      Note(
        id: 'n1',
        title: 'Design System Polish',
        content: 'Verify Indigo and Lavender contrast in Dark mode.',
        category: NoteCategory.work,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
  }

  @override
  Future<void> seedStarterNotesIfNeeded(String userId) async {}
}

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  required _FakeAuthService authService,
  required _FakeUserProfileService profileService,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  SharedPreferences.setMockInitialValues({
    'noteflow_onboarding_completed': true,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseInitStatusProvider.overrideWithValue(FirebaseInitStatus.ready),
        sharedPreferencesProvider.overrideWithValue(prefs),
        splashCompletedProvider.overrideWith(_ImmediateSplashNotifier.new),
        authServiceProvider.overrideWithValue(authService),
        userProfileServiceProvider.overrideWithValue(profileService),
        notesServiceProvider.overrideWithValue(_FakeNotesService()),
      ],
      child: const NoteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  testWidgets(
    'Settings switches and persists Light and Dark themes and opens About & Help',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService, initialUser: alice);
      addTearDown(authService.dispose);

      final prefs = await _pumpApp(
        tester,
        authService: authService,
        profileService: profileService,
      );

      // Navigate to Settings via Profile menu.
      await tester.tap(find.byTooltip('Profile menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Workspace & Sync'), findsOneWidget);

      // Switch to Dark mode and verify theme brightness + SharedPreferences persistence.
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(prefs.getString('noteflow_theme_mode'), 'dark');
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.dark,
      );

      // Switch to Light mode and verify persistence.
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(prefs.getString('noteflow_theme_mode'), 'light');
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.light,
      );

      // Navigate to Help & Support and expand an FAQ item.
      final helpTile = find.text('Help & Support');
      await tester.ensureVisible(helpTile);
      await tester.tap(helpTile);
      await tester.pumpAndSettle();
      expect(find.text('Frequently Asked Questions'), findsOneWidget);

      await tester.tap(find.text('How does cloud synchronization work?'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('streams changes directly from Cloud Firestore'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Navigate to About NoteFlow.
      final aboutTile = find.text('About NoteFlow');
      await tester.ensureVisible(aboutTile);
      await tester.tap(aboutTile);
      await tester.pumpAndSettle();
      expect(find.text('Version 1.0.0'), findsOneWidget);
      expect(find.text('Private User-Scoped Storage'), findsOneWidget);
    },
  );

  testWidgets(
    'Profile screen updates user name, validates input, and logout dialog can cancel or confirm',
    (tester) async {
      final created = DateTime(2026, 12, 1, 10, 0);
      final alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
        createdAt: created,
        updatedAt: created,
      );
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService, initialUser: alice);
      addTearDown(authService.dispose);

      await _pumpApp(
        tester,
        authService: authService,
        profileService: profileService,
      );

      // Open Profile screen.
      await tester.tap(find.byTooltip('Profile menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('uid-alice'), findsOneWidget);
      expect(find.text('1 note'), findsOneWidget);

      // Validate short name error.
      await tester.enterText(find.byType(TextFormField).first, 'A');
      final updateBtn = find.text('Update Name');
      await tester.ensureVisible(updateBtn);
      await tester.tap(updateBtn);
      await tester.pumpAndSettle();
      expect(
        find.text('Full name must be at least 2 characters.'),
        findsOneWidget,
      );

      // Update name successfully.
      await tester.enterText(
        find.byType(TextFormField).first,
        'Alice M. Mercer',
      );
      await tester.ensureVisible(updateBtn);
      await tester.tap(updateBtn);
      await tester.pumpAndSettle();
      expect(find.text('Your profile name has been updated.'), findsOneWidget);
      expect(find.text('Alice M. Mercer'), findsWidgets);

      // Trigger Logout confirmation dialog -> tap Stay Signed In -> stays signed in.
      final signOutBtn = find.text('Sign Out');
      await tester.ensureVisible(signOutBtn);
      await tester.tap(signOutBtn);
      await tester.pumpAndSettle();
      expect(find.text('Sign out of NoteFlow?'), findsOneWidget);

      await tester.tap(find.text('Stay Signed In'));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);

      // Trigger Logout confirmation dialog -> confirm Sign Out -> redirects to Login.
      await tester.ensureVisible(signOutBtn);
      await tester.tap(signOutBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets(
    'Small phone viewport (360x640) renders Dashboard and Dark Mode without overflow',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService, initialUser: alice);
      addTearDown(authService.dispose);

      await _pumpApp(
        tester,
        authService: authService,
        profileService: profileService,
        surfaceSize: const Size(360, 640),
      );

      expect(find.textContaining('Alice Mercer'), findsOneWidget);
      expect(find.text('Design System Polish'), findsWidgets);

      // Toggle dark theme on compact phone screen.
      await tester.tap(find.byTooltip('Switch to dark theme'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('All Notes'))).brightness,
        Brightness.dark,
      );
    },
  );
}
