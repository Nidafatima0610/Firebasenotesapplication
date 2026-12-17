import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:firebase_notes_application/services/notes_firestore_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the Cloud Firestore notes repository.
final notesServiceProvider = Provider<NotesService>((ref) {
  return FirestoreNotesService(ref.watch(firebaseFirestoreProvider));
});

/// Real-time stream of notes strictly scoped to the currently authenticated user.
/// Automatically seeds private starter notes once on a new user's first login.
final notesStreamProvider = StreamProvider<List<Note>>(
  (ref) async* {
    final uid = ref.watch(
      authStateProvider.select((state) => state.value?.uid),
    );
    if (uid == null || uid.trim().isEmpty) {
      yield const <Note>[];
      return;
    }

    final notesService = ref.watch(notesServiceProvider);
    final prefs = ref.watch(localPreferencesServiceProvider);

    if (!prefs.isStarterNotesSeeded(uid)) {
      try {
        await notesService.seedStarterNotesIfNeeded(uid);
        await prefs.setStarterNotesSeeded(uid);
      } on NoteException catch (error) {
        if (error.code == 'permission-denied' ||
            error.code == 'unauthenticated') {
          rethrow;
        }
        debugPrint(
          'NoteFlow starter notes seeding deferred (${error.code}): ${error.message}',
        );
      }
    }

    yield* notesService.watchNotes(uid);
  },
  retry: (retryCount, error) {
    if (error is NoteException &&
        (error.code == 'permission-denied' ||
            error.code == 'unauthenticated' ||
            error.code == 'firebase-not-configured')) {
      return null;
    }
    if (retryCount >= 2) {
      return null;
    }
    return const Duration(milliseconds: 400);
  },
);

/// Manages the active search query on the Home Dashboard.
class NotesSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }

  void clear() {
    state = '';
  }
}

final notesSearchQueryProvider =
    NotifierProvider<NotesSearchQueryNotifier, String>(
      NotesSearchQueryNotifier.new,
    );

/// Manages the active category filter (`null` represents all categories).
class SelectedNoteCategoryNotifier extends Notifier<NoteCategory?> {
  @override
  NoteCategory? build() => null;

  void select(NoteCategory? category) {
    state = category;
  }

  void clear() {
    state = null;
  }
}

final selectedNoteCategoryProvider =
    NotifierProvider<SelectedNoteCategoryNotifier, NoteCategory?>(
      SelectedNoteCategoryNotifier.new,
    );

/// Manages and persists whether notes are displayed in grid or list layout.
class NotesGridLayoutNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.read(localPreferencesServiceProvider).isNotesGridLayout();
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    await ref.read(localPreferencesServiceProvider).setNotesGridLayout(next);
  }

  Future<void> setGrid(bool isGrid) async {
    state = isGrid;
    await ref.read(localPreferencesServiceProvider).setNotesGridLayout(isGrid);
  }
}

final notesGridLayoutProvider = NotifierProvider<NotesGridLayoutNotifier, bool>(
  NotesGridLayoutNotifier.new,
);

/// Applies search and category filters over [notesStreamProvider].
final filteredNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final notesAsync = ref.watch(notesStreamProvider);
  final query = ref.watch(notesSearchQueryProvider);
  final selectedCategory = ref.watch(selectedNoteCategoryProvider);

  return notesAsync.whenData((notes) {
    return notes.where((note) {
      final matchesCategory =
          selectedCategory == null || note.category == selectedCategory;
      final matchesQuery = note.matchesQuery(query);
      return matchesCategory && matchesQuery;
    }).toList();
  });
});

/// Returns up to 3 most recently updated notes for the dashboard's Recent section.
final recentNotesProvider = Provider<List<Note>>((ref) {
  final notes = ref.watch(notesStreamProvider).value ?? const <Note>[];
  if (notes.isEmpty) {
    return const <Note>[];
  }
  final sorted = [...notes]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return sorted.take(3).toList();
});
