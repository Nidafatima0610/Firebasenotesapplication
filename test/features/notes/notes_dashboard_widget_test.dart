import 'dart:async';

import 'package:firebase_notes_application/app.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/firebase/firebase_initializer.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/models/starter_notes.dart';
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
  @override
  Future<AppUser?> fetchUserProfile(String uid) async => null;

  @override
  Future<void> upsertUserProfile(AppUser user) async {}

  @override
  Stream<AppUser?> watchUserProfile(String uid) => Stream<AppUser?>.value(null);
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({AppUser? initialUser}) : _currentUser = initialUser;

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

  void switchUser(AppUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = AppUser(
      uid: email == 'bob@noteflow.app' ? 'uid-bob' : 'uid-alice',
      email: email,
      fullName: email == 'bob@noteflow.app' ? 'Bob Chen' : 'Alice Mercer',
    );
    switchUser(user);
    return user;
  }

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
    final updated = _currentUser!.copyWith(fullName: fullName.trim());
    switchUser(updated);
    return updated;
  }

  @override
  Future<void> signOut() async {
    switchUser(null);
  }

  void dispose() {
    _controller.close();
  }
}

class _FakeNotesService implements NotesService {
  final Map<String, List<Note>> _notesByUser = {};
  final Set<String> _seededUsers = {};
  final StreamController<String> _changeSignal =
      StreamController<String>.broadcast();
  int _seq = 0;
  int seedCalls = 0;
  NoteException? nextWatchError;
  NoteException? nextCreateError;

  void markSeeded(String userId) {
    _seededUsers.add(userId);
  }

  void seedNotes(String userId, List<Note> notes) {
    _seededUsers.add(userId);
    _notesByUser[userId] = List<Note>.from(notes);
    _changeSignal.add(userId);
  }

  @override
  Future<void> seedStarterNotesIfNeeded(String userId) async {
    seedCalls++;
    if (_seededUsers.contains(userId)) {
      return;
    }
    final existing = _notesByUser[userId];
    if (existing != null && existing.isNotEmpty) {
      _seededUsers.add(userId);
      return;
    }
    _seededUsers.add(userId);
    _notesByUser[userId] = StarterNotesFactory.buildStarterNotes();
    _changeSignal.add(userId);
  }

  List<Note> _sortedFor(String userId) {
    final list = List<Note>.from(_notesByUser[userId] ?? const <Note>[]);
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Stream<List<Note>> watchNotes(String userId) async* {
    if (nextWatchError != null) {
      final err = nextWatchError!;
      nextWatchError = null;
      throw err;
    }
    yield _sortedFor(userId);
    await for (final changedUserId in _changeSignal.stream) {
      if (changedUserId == userId) {
        yield _sortedFor(userId);
      }
    }
  }

  @override
  Future<Note?> fetchNote({
    required String userId,
    required String noteId,
  }) async {
    for (final note in _notesByUser[userId] ?? const <Note>[]) {
      if (note.id == noteId) return note;
    }
    return null;
  }

  @override
  Future<Note> createNote({
    required String userId,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) async {
    if (nextCreateError != null) {
      final err = nextCreateError!;
      nextCreateError = null;
      throw err;
    }
    _seq++;
    final now = DateTime.now();
    final note = Note(
      id: 'note-$_seq',
      title: title.trim(),
      content: content.trim(),
      category: category,
      createdAt: now,
      updatedAt: now,
      imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
    );
    _notesByUser.putIfAbsent(userId, () => <Note>[]).add(note);
    _changeSignal.add(userId);
    return note;
  }

  @override
  Future<Note> updateNote({
    required String userId,
    required Note existingNote,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) async {
    final list = _notesByUser[userId] ?? <Note>[];
    final index = list.indexWhere((n) => n.id == existingNote.id);
    final updated = existingNote.copyWith(
      title: title.trim(),
      content: content.trim(),
      category: category,
      updatedAt: DateTime.now().add(const Duration(seconds: 1)),
      imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
      clearImageUrl: imageUrl == null || imageUrl.trim().isEmpty,
    );
    if (index != -1) {
      list[index] = updated;
    }
    _changeSignal.add(userId);
    return updated;
  }

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    _notesByUser[userId]?.removeWhere((n) => n.id == noteId);
    _changeSignal.add(userId);
  }

  void dispose() {
    _changeSignal.close();
  }
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required _FakeAuthService authService,
  required _FakeNotesService notesService,
}) async {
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
        userProfileServiceProvider.overrideWithValue(_FakeUserProfileService()),
        notesServiceProvider.overrideWithValue(notesService),
      ],
      child: const NoteFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Empty state, add note, draft restore, edit note, and delete note work end-to-end',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final authService = _FakeAuthService(initialUser: alice);
      final notesService = _FakeNotesService()..markSeeded('uid-alice');
      addTearDown(() {
        authService.dispose();
        notesService.dispose();
      });

      await _pumpDashboard(
        tester,
        authService: authService,
        notesService: notesService,
      );

      // Greeting, count, and empty state.
      expect(find.textContaining('Alice Mercer'), findsOneWidget);
      expect(find.text('0 Notes'), findsOneWidget);
      expect(find.text('Your NoteFlow space is ready'), findsOneWidget);

      // Open New Note editor via FAB.
      await tester.tap(find.text('New Note'));
      await tester.pumpAndSettle();
      expect(find.text('New Note'), findsOneWidget);

      // Type draft and navigate back to verify draft preservation.
      await tester.enterText(find.byType(TextFormField).at(0), 'Roadmap Draft');
      await tester.tap(find.byTooltip('Back to notes'));
      await tester.pumpAndSettle();

      // Reopen New Note -> draft restored banner & title preserved.
      await tester.tap(find.text('New Note'));
      await tester.pumpAndSettle();
      expect(find.text('Unsaved draft restored'), findsOneWidget);
      expect(find.text('Roadmap Draft'), findsOneWidget);

      // Select category Work, fill content, save note.
      await tester.tap(find.text('Work'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Prepare Q1 architecture slides',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Dashboard updates immediately with 1 Note in All Notes (no redundant Recent strip when <= 3 notes).
      expect(find.text('1 Note'), findsOneWidget);
      expect(find.text('Recent Notes'), findsNothing);
      expect(find.text('All Notes'), findsOneWidget);
      expect(find.text('Roadmap Draft'), findsOneWidget);

      // Edit the existing note.
      final noteCardFinder = find.text('Roadmap Draft').last;
      await tester.ensureVisible(noteCardFinder);
      await tester.tap(noteCardFinder);
      await tester.pumpAndSettle();
      expect(find.text('Edit Note'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Roadmap Finalized',
      );
      final saveChangesBtn = find.text('Save Changes');
      await tester.ensureVisible(saveChangesBtn);
      await tester.tap(saveChangesBtn);
      await tester.pumpAndSettle();

      expect(find.text('Roadmap Finalized'), findsWidgets);

      // Delete via card popup menu with confirmation dialog.
      final actionsMenuFinder = find.byTooltip('Note actions').last;
      await tester.ensureVisible(actionsMenuFinder);
      await tester.tap(actionsMenuFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete note'));
      await tester.pumpAndSettle();

      expect(find.text('Delete note?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('0 Notes'), findsOneWidget);
      expect(find.text('Your NoteFlow space is ready'), findsOneWidget);
    },
  );

  testWidgets(
    'Real-time search, category filtering, layout toggle, and user isolation work accurately',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final authService = _FakeAuthService(initialUser: alice);
      final notesService = _FakeNotesService()..markSeeded('uid-alice');
      addTearDown(() {
        authService.dispose();
        notesService.dispose();
      });

      final now = DateTime(2026, 12, 15, 8, 0);
      notesService.seedNotes('uid-alice', [
        Note(
          id: 'a1',
          title: 'Project Sync',
          content: 'Discuss Firebase rules with team',
          category: NoteCategory.work,
          createdAt: now,
          updatedAt: now,
        ),
        Note(
          id: 'a2',
          title: 'Dart Generics',
          content: 'Review covariance and Riverpod providers',
          category: NoteCategory.study,
          createdAt: now,
          updatedAt: now.add(const Duration(minutes: 5)),
        ),
      ]);
      notesService.seedNotes('uid-bob', [
        Note(
          id: 'b1',
          title: 'Bob Private Secret',
          content: 'Only Bob should see this note',
          category: NoteCategory.important,
          createdAt: now,
          updatedAt: now,
        ),
      ]);

      await _pumpDashboard(
        tester,
        authService: authService,
        notesService: notesService,
      );

      // Alice sees only Alice's 2 notes, never Bob's note.
      expect(find.text('2 Notes'), findsOneWidget);
      expect(find.text('Project Sync'), findsWidgets);
      expect(find.text('Dart Generics'), findsWidgets);
      expect(find.text('Bob Private Secret'), findsNothing);

      // Real-time search by content.
      await tester.enterText(find.byType(TextField).first, 'covariance');
      await tester.pumpAndSettle();
      expect(find.text('Dart Generics'), findsOneWidget);
      expect(find.text('Project Sync'), findsNothing);

      // Clear search button restores all notes.
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Project Sync'), findsWidgets);

      // Category filtering.
      await tester.tap(find.text('Work').first);
      await tester.pumpAndSettle();
      expect(find.text('Project Sync'), findsOneWidget);
      expect(find.text('Dart Generics'), findsNothing);

      // Search + category mismatch shows no-results screen and Clear Filters resets.
      await tester.enterText(
        find.byType(TextField).first,
        'nonexistent-keyword',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching notes found'), findsOneWidget);

      final clearFiltersBtn = find.text('Clear Filters');
      await tester.ensureVisible(clearFiltersBtn);
      await tester.tap(clearFiltersBtn);
      await tester.pumpAndSettle();
      expect(find.text('Dart Generics'), findsWidgets);

      // Toggle layout from grid to list.
      final toggleLayoutBtn = find.byTooltip('Switch to list view');
      await tester.ensureVisible(toggleLayoutBtn);
      await tester.tap(toggleLayoutBtn);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Switch to grid view'), findsOneWidget);

      // Switch user to Bob -> sees only Bob's note, never Alice's.
      final profileMenuBtn = find.byTooltip('Profile menu');
      await tester.ensureVisible(profileMenuBtn);
      await tester.tap(profileMenuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out of NoteFlow?'), findsOneWidget);
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'bob@noteflow.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      final signInBtn = find.text('Sign In');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Bob Chen'), findsOneWidget);
      expect(find.text('1 Note'), findsOneWidget);
      expect(find.text('Bob Private Secret'), findsWidgets);
      expect(find.text('Project Sync'), findsNothing);
    },
  );

  testWidgets(
    'Displays friendly error and Retry Sync recovery on Firestore failures and stops save spinner on error',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final authService = _FakeAuthService(initialUser: alice);
      final notesService = _FakeNotesService()
        ..markSeeded('uid-alice')
        ..nextWatchError = const NoteException(
          'Permission denied while accessing Cloud Firestore.',
          code: 'permission-denied',
        );
      addTearDown(() {
        authService.dispose();
        notesService.dispose();
      });

      await _pumpDashboard(
        tester,
        authService: authService,
        notesService: notesService,
      );

      expect(find.text('Could not sync notes'), findsOneWidget);
      expect(
        find.text('Permission denied while accessing Cloud Firestore.'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Retry Sync'));
      await tester.tap(find.text('Retry Sync'));
      await tester.pumpAndSettle();

      expect(find.text('Your NoteFlow space is ready'), findsOneWidget);

      // Simulate createNote failure -> spinner stops and error banner renders.
      notesService.nextCreateError = const NoteException(
        'Syncing timed out. Please check your internet connection and try again.',
        code: 'timeout',
      );
      await tester.tap(find.text('New Note'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Offline Note');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Verify save spinner stops cleanly on failure.',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Syncing timed out. Please check your internet connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Save'), findsOneWidget);
    },
  );

  testWidgets(
    'Seeds 3 private starter notes once on first login, supports editing/deleting, distinguishes user notes, and never recreates deleted starter notes',
    (tester) async {
      const alice = AppUser(
        uid: 'uid-alice',
        email: 'alice@noteflow.app',
        fullName: 'Alice Mercer',
      );
      final authService = _FakeAuthService(initialUser: alice);
      final notesService = _FakeNotesService();
      addTearDown(() {
        authService.dispose();
        notesService.dispose();
      });

      await _pumpDashboard(
        tester,
        authService: authService,
        notesService: notesService,
      );

      // 3 starter notes appear automatically on first login, clearly labeled Starter.
      expect(find.text('3 Notes'), findsOneWidget);
      expect(find.text('Welcome to NoteFlow'), findsOneWidget);
      expect(find.text('My Daily Goals'), findsOneWidget);
      expect(find.text('My Ideas'), findsOneWidget);
      expect(find.text('Starter'), findsNWidgets(3));
      expect(find.text('Recent Notes'), findsNothing);

      // Edit a starter note.
      await tester.tap(find.text('Welcome to NoteFlow'));
      await tester.pumpAndSettle();
      expect(find.text('Starter Note'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Welcome Customized',
      );
      final saveChangesBtn = find.text('Save Changes');
      await tester.ensureVisible(saveChangesBtn);
      await tester.tap(saveChangesBtn);
      await tester.pumpAndSettle();
      expect(find.text('Welcome Customized'), findsOneWidget);

      // Create a normal user note -> now 4 notes (Recent Notes appears) and only 3 Starter badges.
      await tester.tap(find.text('Add Note'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'My Custom Note',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Created by user without starter badge.',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('4 Notes'), findsOneWidget);
      expect(find.text('Recent Notes'), findsOneWidget);
      expect(find.text('My Custom Note'), findsWidgets);
      expect(find.text('Starter'), findsWidgets);

      // Delete all 3 starter notes directly through the service/UI and verify they do NOT come back on re-login.
      await notesService.deleteNote(
        userId: 'uid-alice',
        noteId: StarterNotesFactory.welcomeId,
      );
      await notesService.deleteNote(
        userId: 'uid-alice',
        noteId: StarterNotesFactory.dailyGoalsId,
      );
      await notesService.deleteNote(
        userId: 'uid-alice',
        noteId: StarterNotesFactory.ideasId,
      );
      await tester.pumpAndSettle();

      expect(find.text('1 Note'), findsOneWidget);
      expect(find.text('Starter'), findsNothing);
      expect(find.text('My Custom Note'), findsOneWidget);

      // Sign out and sign back in as Alice -> deleted starter notes are NOT recreated.
      final profileMenuBtn = find.byTooltip('Profile menu');
      await tester.ensureVisible(profileMenuBtn);
      await tester.tap(profileMenuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'alice@noteflow.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      final signInBtn = find.text('Sign In');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      expect(find.text('1 Note'), findsOneWidget);
      expect(find.text('Starter'), findsNothing);
      expect(find.text('Welcome Customized'), findsNothing);

      // Sign in as Bob -> Bob gets his own private 3 starter notes.
      await tester.ensureVisible(profileMenuBtn);
      await tester.tap(profileMenuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'bob@noteflow.app',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
      await tester.ensureVisible(signInBtn);
      await tester.tap(signInBtn);
      await tester.pumpAndSettle();

      expect(find.text('3 Notes'), findsOneWidget);
      expect(find.text('Welcome to NoteFlow'), findsOneWidget);
      expect(find.text('My Custom Note'), findsNothing);
    },
  );
}
