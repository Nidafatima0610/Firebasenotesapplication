import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/notes_providers.dart';
import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents UI status for create, update, and delete note mutations.
@immutable
class NotesActionState {
  const NotesActionState({
    this.isSaving = false,
    this.isDeleting = false,
    this.errorMessage,
    this.successMessage,
  });

  final bool isSaving;
  final bool isDeleting;
  final String? errorMessage;
  final String? successMessage;

  bool get isBusy => isSaving || isDeleting;

  static const NotesActionState idle = NotesActionState();
}

/// Coordinates note mutations and per-user draft persistence.
class NotesController extends Notifier<NotesActionState> {
  @override
  NotesActionState build() => NotesActionState.idle;

  String? get _currentUid => ref.read(authStateProvider).value?.uid;

  void clearFeedback() {
    if (state.errorMessage != null || state.successMessage != null) {
      state = NotesActionState(
        isSaving: state.isSaving,
        isDeleting: state.isDeleting,
      );
    }
  }

  NoteDraft? loadDraft() {
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      return null;
    }
    return ref.read(localPreferencesServiceProvider).getNoteDraft(uid);
  }

  Future<void> saveDraft(NoteDraft draft) async {
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      return;
    }
    await ref.read(localPreferencesServiceProvider).saveNoteDraft(uid, draft);
  }

  Future<void> clearDraft() async {
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      return;
    }
    await ref.read(localPreferencesServiceProvider).clearNoteDraft(uid);
  }

  Future<Note?> createNote({
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) async {
    if (state.isBusy) {
      return null;
    }
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      state = const NotesActionState(
        errorMessage: 'Please sign in before creating notes.',
      );
      return null;
    }

    state = const NotesActionState(isSaving: true);
    try {
      final created = await ref
          .read(notesServiceProvider)
          .createNote(
            userId: uid,
            title: title,
            content: content,
            category: category,
            imageUrl: imageUrl,
          );
      await ref.read(localPreferencesServiceProvider).clearNoteDraft(uid);
      state = const NotesActionState(successMessage: 'Note created.');
      return created;
    } on AppException catch (error) {
      state = NotesActionState(errorMessage: error.message);
      return null;
    } catch (error) {
      state = NotesActionState(
        errorMessage: FirebaseErrorMapper.mapNoteException(error).message,
      );
      return null;
    } finally {
      if (state.isSaving) {
        state = NotesActionState(
          errorMessage: state.errorMessage,
          successMessage: state.successMessage,
        );
      }
    }
  }

  Future<Note?> updateNote({
    required Note existingNote,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) async {
    if (state.isBusy) {
      return null;
    }
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      state = const NotesActionState(
        errorMessage: 'Please sign in before updating notes.',
      );
      return null;
    }

    state = const NotesActionState(isSaving: true);
    try {
      final updated = await ref
          .read(notesServiceProvider)
          .updateNote(
            userId: uid,
            existingNote: existingNote,
            title: title,
            content: content,
            category: category,
            imageUrl: imageUrl,
          );
      state = const NotesActionState(successMessage: 'Note updated.');
      return updated;
    } on AppException catch (error) {
      state = NotesActionState(errorMessage: error.message);
      return null;
    } catch (error) {
      state = NotesActionState(
        errorMessage: FirebaseErrorMapper.mapNoteException(error).message,
      );
      return null;
    } finally {
      if (state.isSaving) {
        state = NotesActionState(
          errorMessage: state.errorMessage,
          successMessage: state.successMessage,
        );
      }
    }
  }

  Future<bool> deleteNote(String noteId) async {
    if (state.isBusy) {
      return false;
    }
    final uid = _currentUid;
    if (uid == null || uid.trim().isEmpty) {
      state = const NotesActionState(
        errorMessage: 'Please sign in before deleting notes.',
      );
      return false;
    }

    state = const NotesActionState(isDeleting: true);
    try {
      await ref
          .read(notesServiceProvider)
          .deleteNote(userId: uid, noteId: noteId);
      state = const NotesActionState(successMessage: 'Note deleted.');
      return true;
    } on AppException catch (error) {
      state = NotesActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = NotesActionState(
        errorMessage: FirebaseErrorMapper.mapNoteException(error).message,
      );
      return false;
    } finally {
      if (state.isDeleting) {
        state = NotesActionState(
          errorMessage: state.errorMessage,
          successMessage: state.successMessage,
        );
      }
    }
  }
}

final notesControllerProvider =
    NotifierProvider<NotesController, NotesActionState>(NotesController.new);
