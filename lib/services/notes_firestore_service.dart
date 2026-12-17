import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/models/starter_notes.dart';

/// Contract for managing user-scoped notes in Cloud Firestore.
abstract class NotesService {
  Stream<List<Note>> watchNotes(String userId);

  Future<void> seedStarterNotesIfNeeded(String userId);

  Future<Note?> fetchNote({required String userId, required String noteId});

  Future<Note> createNote({
    required String userId,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  });

  Future<Note> updateNote({
    required String userId,
    required Note existingNote,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  });

  Future<void> deleteNote({required String userId, required String noteId});
}

/// Cloud Firestore implementation storing notes strictly under
/// `users/{userId}/notes/{noteId}`.
class FirestoreNotesService implements NotesService {
  const FirestoreNotesService(this._firestore);

  final FirebaseFirestore? _firestore;

  static const Duration _writeTimeout = Duration(seconds: 12);
  static const Duration _readTimeout = Duration(seconds: 10);

  CollectionReference<Map<String, dynamic>> _notesCollection(String userId) {
    final firestore = _firestore;
    if (firestore == null) {
      throw const FirebaseNotConfiguredException();
    }
    if (userId.trim().isEmpty) {
      throw const NoteException(
        'You must be signed in to access your notes.',
        code: 'unauthenticated',
      );
    }

    return firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.notesCollection);
  }

  @override
  Stream<List<Note>> watchNotes(String userId) {
    if (_firestore == null || userId.trim().isEmpty) {
      return Stream<List<Note>>.value(const <Note>[]);
    }

    return _notesCollection(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Note.fromMap(doc.data(), id: doc.id))
              .toList(),
        )
        .handleError((Object error) {
          throw FirebaseErrorMapper.mapNoteException(error);
        });
  }

  @override
  Future<void> seedStarterNotesIfNeeded(String userId) async {
    final firestore = _firestore;
    if (firestore == null || userId.trim().isEmpty) {
      return;
    }

    try {
      final userDocRef = firestore
          .collection(AppConstants.usersCollection)
          .doc(userId);
      final userSnapshot = await userDocRef.get().timeout(_readTimeout);
      final userData = userSnapshot.data();
      if (userData != null && userData['starterNotesSeeded'] == true) {
        return;
      }

      final notesRef = _notesCollection(userId);
      final existingSnapshot = await notesRef
          .limit(1)
          .get()
          .timeout(_readTimeout);
      if (existingSnapshot.docs.isNotEmpty) {
        await userDocRef
            .set(<String, dynamic>{
              'uid': userId,
              'starterNotesSeeded': true,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true))
            .timeout(_writeTimeout);
        return;
      }

      final batch = firestore.batch();
      final starterNotes = StarterNotesFactory.buildStarterNotes();
      for (final note in starterNotes) {
        batch.set(notesRef.doc(note.id), <String, dynamic>{
          'id': note.id,
          'title': note.title,
          'content': note.content,
          'category': note.category.name,
          'isStarter': true,
          'createdAt': Timestamp.fromDate(note.createdAt),
          'updatedAt': Timestamp.fromDate(note.updatedAt),
        });
      }
      batch.set(userDocRef, <String, dynamic>{
        'uid': userId,
        'starterNotesSeeded': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await batch.commit().timeout(_writeTimeout);
    } catch (error) {
      throw FirebaseErrorMapper.mapNoteException(error);
    }
  }

  @override
  Future<Note?> fetchNote({
    required String userId,
    required String noteId,
  }) async {
    try {
      final doc = await _notesCollection(userId)
          .doc(noteId)
          .get()
          .timeout(_readTimeout);
      final data = doc.data();
      if (!doc.exists || data == null) {
        return null;
      }
      return Note.fromMap(data, id: doc.id);
    } catch (error) {
      throw FirebaseErrorMapper.mapNoteException(error);
    }
  }

  @override
  Future<Note> createNote({
    required String userId,
    required String title,
    required String content,
    required NoteCategory category,
    String? imageUrl,
  }) async {
    try {
      final collection = _notesCollection(userId);
      final docRef = collection.doc();
      final now = DateTime.now();
      final normalizedImageUrl = _cleanImageUrl(imageUrl);

      final note = Note(
        id: docRef.id,
        title: title.trim(),
        content: content.trim(),
        category: category,
        createdAt: now,
        updatedAt: now,
        imageUrl: normalizedImageUrl,
      );

      await docRef
          .set(<String, dynamic>{
            'id': note.id,
            'title': note.title,
            'content': note.content,
            'category': note.category.name,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            'imageUrl': ?normalizedImageUrl,
          })
          .timeout(_writeTimeout);

      return note;
    } catch (error) {
      throw FirebaseErrorMapper.mapNoteException(error);
    }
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
    try {
      final docRef = _notesCollection(userId).doc(existingNote.id);
      final now = DateTime.now();
      final normalizedImageUrl = _cleanImageUrl(imageUrl);

      final updated = existingNote.copyWith(
        title: title.trim(),
        content: content.trim(),
        category: category,
        updatedAt: now,
        imageUrl: normalizedImageUrl,
        clearImageUrl: normalizedImageUrl == null,
      );

      final payload = <String, dynamic>{
        'id': updated.id,
        'title': updated.title,
        'content': updated.content,
        'category': updated.category.name,
        if (updated.isStarter) 'isStarter': true,
        'updatedAt': FieldValue.serverTimestamp(),
        'imageUrl': normalizedImageUrl ?? FieldValue.delete(),
      };

      await docRef.update(payload).timeout(_writeTimeout);
      return updated;
    } catch (error) {
      throw FirebaseErrorMapper.mapNoteException(error);
    }
  }

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    try {
      await _notesCollection(userId)
          .doc(noteId)
          .delete()
          .timeout(_writeTimeout);
    } catch (error) {
      throw FirebaseErrorMapper.mapNoteException(error);
    }
  }

  static String? _cleanImageUrl(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
