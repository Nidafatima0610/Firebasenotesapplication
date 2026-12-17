import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_notes_application/models/note_category.dart';
import 'package:flutter/foundation.dart';

/// Immutable domain and Firestore model for a user's note stored at
/// `users/{userId}/notes/{noteId}`.
@immutable
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.isStarter = false,
  });

  final String id;
  final String title;
  final String content;
  final NoteCategory category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? imageUrl;
  final bool isStarter;

  bool get hasImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool matchesQuery(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return true;
    }
    return title.toLowerCase().contains(trimmed) ||
        content.toLowerCase().contains(trimmed);
  }

  factory Note.fromMap(Map<String, dynamic> map, {required String id}) {
    final now = DateTime.now();
    return Note(
      id: id,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      category: NoteCategory.fromName(map['category'] as String?),
      createdAt: _parseTimestamp(map['createdAt']) ?? now,
      updatedAt: _parseTimestamp(map['updatedAt']) ?? now,
      imageUrl: _normalizeOptionalUrl(map['imageUrl'] as String?),
      isStarter: (map['isStarter'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'category': category.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (isStarter) 'isStarter': true,
      if (hasImage) 'imageUrl': imageUrl!.trim(),
    };
  }

  Note copyWith({
    String? id,
    String? title,
    String? content,
    NoteCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imageUrl,
    bool clearImageUrl = false,
    bool? isStarter,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      isStarter: isStarter ?? this.isStarter,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Note &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            content == other.content &&
            category == other.category &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt &&
            imageUrl == other.imageUrl &&
            isStarter == other.isStarter;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    category,
    createdAt,
    updatedAt,
    imageUrl,
    isStarter,
  );

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String? _normalizeOptionalUrl(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// Lightweight local draft model preserved per-user before saving a new note.
@immutable
class NoteDraft {
  const NoteDraft({
    this.title = '',
    this.content = '',
    this.category = NoteCategory.personal,
    this.imageUrl,
  });

  final String title;
  final String content;
  final NoteCategory category;
  final String? imageUrl;

  bool get isEmpty =>
      title.trim().isEmpty &&
      content.trim().isEmpty &&
      (imageUrl == null || imageUrl!.trim().isEmpty);

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title,
      'content': content,
      'category': category.name,
      if (imageUrl != null && imageUrl!.trim().isNotEmpty)
        'imageUrl': imageUrl!.trim(),
    };
  }

  factory NoteDraft.fromJson(Map<String, dynamic> json) {
    return NoteDraft(
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      category: NoteCategory.fromName(json['category'] as String?),
      imageUrl: json['imageUrl'] as String?,
    );
  }
}
