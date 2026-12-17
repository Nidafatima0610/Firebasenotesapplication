import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/core/utils/validators.dart';
import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:firebase_notes_application/models/starter_notes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Note & NoteCategory', () {
    test('NoteCategory.fromName resolves known and unknown values safely', () {
      expect(NoteCategory.fromName('work'), NoteCategory.work);
      expect(NoteCategory.fromName('Study'), NoteCategory.study);
      expect(NoteCategory.fromName('important'), NoteCategory.important);
      expect(NoteCategory.fromName('unknown_cat'), NoteCategory.other);
      expect(NoteCategory.fromName(null), NoteCategory.personal);
    });

    test('Note serializes to and from Firestore map accurately', () {
      final created = DateTime.utc(2026, 12, 15, 7, 0);
      final updated = DateTime.utc(2026, 12, 15, 8, 30);
      final map = <String, dynamic>{
        'title': 'Sprint Planning',
        'content': 'Finalize Phase 2 milestones',
        'category': 'work',
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
        'imageUrl': 'https://example.com/diagram.png',
      };

      final note = Note.fromMap(map, id: 'note-1');
      expect(note.id, 'note-1');
      expect(note.title, 'Sprint Planning');
      expect(note.content, 'Finalize Phase 2 milestones');
      expect(note.category, NoteCategory.work);
      expect(note.createdAt.toUtc(), created);
      expect(note.updatedAt.toUtc(), updated);
      expect(note.hasImage, isTrue);

      final roundTrip = note.toMap();
      expect(roundTrip['id'], 'note-1');
      expect(roundTrip['category'], 'work');
      expect(roundTrip['imageUrl'], 'https://example.com/diagram.png');
      expect(roundTrip.containsKey('isStarter'), isFalse);

      final starter = note.copyWith(isStarter: true);
      expect(starter.toMap()['isStarter'], isTrue);
      expect(Note.fromMap(starter.toMap(), id: 'note-1').isStarter, isTrue);
    });

    test('StarterNotesFactory produces 3 distinct private starter notes', () {
      final starters = StarterNotesFactory.buildStarterNotes();
      expect(starters.length, 3);
      expect(starters.map((n) => n.title), [
        'Welcome to NoteFlow',
        'My Daily Goals',
        'My Ideas',
      ]);
      expect(starters.every((n) => n.isStarter), isTrue);
    });

    test('Note.matchesQuery searches title and content case-insensitively', () {
      final note = Note(
        id: 'n1',
        title: 'Flutter Architecture',
        content: 'Use Riverpod and GoRouter for clean state.',
        category: NoteCategory.study,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      expect(note.matchesQuery(''), isTrue);
      expect(note.matchesQuery('flutter'), isTrue);
      expect(note.matchesQuery('riverpod'), isTrue);
      expect(note.matchesQuery('kubernetes'), isFalse);
    });

    test('NoteDraft serializes and detects empty drafts', () {
      const emptyDraft = NoteDraft();
      expect(emptyDraft.isEmpty, isTrue);

      const activeDraft = NoteDraft(
        title: 'Ideas',
        content: 'Outline dark mode tweaks',
        category: NoteCategory.ideas,
      );
      expect(activeDraft.isEmpty, isFalse);

      final decoded = NoteDraft.fromJson(activeDraft.toJson());
      expect(decoded.title, 'Ideas');
      expect(decoded.content, 'Outline dark mode tweaks');
      expect(decoded.category, NoteCategory.ideas);
    });
  });

  group('NoteValidators & Error Mapper', () {
    test('NoteValidators validates title, content, and optional image URL', () {
      expect(NoteValidators.validateTitle(''), isNotNull);
      expect(NoteValidators.validateTitle('Valid Title'), isNull);

      expect(NoteValidators.validateContent('   '), isNotNull);
      expect(NoteValidators.validateContent('Note body text'), isNull);

      expect(NoteValidators.validateOptionalImageUrl(''), isNull);
      expect(
        NoteValidators.validateOptionalImageUrl('ftp://bad.url'),
        isNotNull,
      );
      expect(
        NoteValidators.validateOptionalImageUrl('https://example.com/img.png'),
        isNull,
      );
    });

    test(
      'FirebaseErrorMapper maps Firestore offline and permission errors',
      () {
        final offline = FirebaseErrorMapper.mapNoteException(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        );
        expect(offline.message, contains('offline or unreachable'));

        final denied = FirebaseErrorMapper.mapNoteException(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        );
        expect(denied.message, contains('Permission denied'));

        final timeout = FirebaseErrorMapper.mapNoteException(
          TimeoutException('Timed out'),
        );
        expect(timeout.code, 'timeout');
        expect(timeout.message, contains('timed out'));
      },
    );
  });
}
