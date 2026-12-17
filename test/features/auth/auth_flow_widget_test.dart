import 'dart:async';

import 'package:firebase_notes_application/app.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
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
  AuthException? nextSignInError;
  AuthException? nextRegisterError;
  AuthException? nextResetError;
  String? lastResetEmail;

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
  }) async {
    if (nextSignInError != null) {
      throw nextSignInError!;
    }
    final user = AppUser(
      uid: 'user-1',
      email: email.trim(),
      fullName: 'Alex Rivera',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (nextRegisterError != null) {
      throw nextRegisterError!;
    }
    final user = AppUser(
      uid: 'user-new',
      email: email.trim(),
      fullName: fullName.trim(),
    );
    await _profileService.upsertUserProfile(user);
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    if (nextResetError != null) {
      throw nextResetError!;
    }
    lastResetEmail = email.trim();
  }

  @override
  Future<AppUser> updateDisplayName({required String fullName}) async {
    final current = _currentUser!;
    final updated = current.copyWith(fullName: fullName.trim());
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

class _EmptyNotesService implements NotesService {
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
  Stream<List<Note>> watchNotes(String userId) =>
      Stream<List<Note>>.value(const <Note>[]);

  @override
  Future<void> seedStarterNotesIfNeeded(String userId) async {}
}

Future<void> _pumpNoteFlow(
  WidgetTester tester, {
  required _FakeAuthService authService,
  required _FakeUserProfileService profileService,
  Map<String, Object> initialPrefs = const {
    'noteflow_onboarding_completed': true,
  },
  FirebaseInitStatus firebaseStatus = FirebaseInitStatus.ready,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseInitStatusProvider.overrideWithValue(firebaseStatus),
        sharedPreferencesProvider.overrideWithValue(prefs),
        splashCompletedProvider.overrideWith(_ImmediateSplashNotifier.new),
        authServiceProvider.overrideWithValue(authService),
        userProfileServiceProvider.overrideWithValue(profileService),
        notesServiceProvider.overrideWithValue(_EmptyNotesService()),
      ],
      child: const NoteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Onboarding advances through pages and completes to Login', (
    tester,
  ) async {
    final profileService = _FakeUserProfileService();
    final authService = _FakeAuthService(profileService);
    addTearDown(authService.dispose);

    await _pumpNoteFlow(
      tester,
      authService: authService,
      profileService: profileService,
      initialPrefs: {},
    );

    expect(
      find.text('A calm space built for your best thinking'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Always in sync, wherever inspiration strikes'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Your notes stay strictly yours'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
    'Login validates inputs, shows errors, toggles password, and signs in',
    (tester) async {
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService);
      addTearDown(authService.dispose);

      await _pumpNoteFlow(
        tester,
        authService: authService,
        profileService: profileService,
      );

      expect(find.text('Welcome back'), findsOneWidget);

      // Submit empty form -> validation errors appear.
      final signInBtn = find.text('Sign In');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      // Toggle password visibility.
      final showPassBtn = find.byTooltip('Show password');
      await tester.ensureVisible(showPassBtn);
      expect(showPassBtn, findsOneWidget);
      await tester.tap(showPassBtn);
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      // Trigger Firebase auth error banner.
      authService.nextSignInError = const AuthException(
        'The email or password you entered is incorrect.',
        code: 'invalid-credential',
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'alex@noteflow.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('The email or password you entered is incorrect.'),
        findsOneWidget,
      );

      // Succeed sign in -> redirects to Home.
      authService.nextSignInError = null;
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Alex Rivera'), findsOneWidget);

      // Open profile menu to verify email and sign out.
      await tester.tap(find.byTooltip('Profile menu'));
      await tester.pumpAndSettle();
      expect(find.text('alex@noteflow.app'), findsOneWidget);

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out of NoteFlow?'), findsOneWidget);

      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets(
    'Register validates fields, creates profile, and navigates to Home',
    (tester) async {
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService);
      addTearDown(authService.dispose);

      await _pumpNoteFlow(
        tester,
        authService: authService,
        profileService: profileService,
      );

      final createAccountNav = find.text('Create account');
      await tester.ensureVisible(createAccountNav);
      await tester.tap(createAccountNav);
      await tester.pumpAndSettle();
      expect(find.text('Create your space'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Maya Lin');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'maya@noteflow.app',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'NoteFlow#2026');
      await tester.enterText(find.byType(TextFormField).at(3), 'Mismatch1');

      final createBtn = find.text('Create Account');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(3), 'NoteFlow#2026');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Maya Lin'), findsOneWidget);
      expect(profileService.profiles['user-new']?.fullName, 'Maya Lin');
    },
  );

  testWidgets(
    'Forgot password sends reset link and renders success and error states',
    (tester) async {
      final profileService = _FakeUserProfileService();
      final authService = _FakeAuthService(profileService);
      addTearDown(authService.dispose);

      await _pumpNoteFlow(
        tester,
        authService: authService,
        profileService: profileService,
      );

      final forgotNav = find.text('Forgot password?');
      await tester.ensureVisible(forgotNav);
      await tester.tap(forgotNav);
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsOneWidget);

      authService.nextResetError = const AuthException(
        'No NoteFlow account was found for that email address.',
        code: 'user-not-found',
      );

      await tester.enterText(
        find.byType(TextFormField).first,
        'missing@noteflow.app',
      );
      final sendBtn = find.text('Send Reset Link');
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('No NoteFlow account was found for that email address.'),
        findsOneWidget,
      );

      authService.nextResetError = null;
      await tester.enterText(
        find.byType(TextFormField).first,
        'alex@noteflow.app',
      );
      await tester.ensureVisible(sendBtn);
      await tester.tap(sendBtn);
      await tester.pumpAndSettle();

      expect(find.text('Reset email sent'), findsOneWidget);
      expect(authService.lastResetEmail, 'alex@noteflow.app');
      expect(find.text('Return to Sign In'), findsOneWidget);
    },
  );
}
