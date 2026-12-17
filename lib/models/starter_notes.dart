import 'package:firebase_notes_application/models/note.dart';
import 'package:firebase_notes_application/models/note_category.dart';

/// Builds the private onboarding starter notes created once for a new user.
abstract final class StarterNotesFactory {
  static const String welcomeId = 'starter_welcome';
  static const String dailyGoalsId = 'starter_daily_goals';
  static const String ideasId = 'starter_ideas';

  static List<Note> buildStarterNotes({DateTime? now}) {
    final baseTime = now ?? DateTime.now();
    return [
      Note(
        id: welcomeId,
        title: 'Welcome to NoteFlow',
        content: 'Your private cloud workspace is ready. Tap any note to edit, organize with categories, search while typing, or create a new note anytime.',
        category: NoteCategory.personal,
        createdAt: baseTime,
        updatedAt: baseTime,
        isStarter: true,
      ),
      Note(
        id: dailyGoalsId,
        title: 'My Daily Goals',
        content: '1. Focus on your top priority for today\n2. Capture quick progress updates\n3. Review completed tasks before wrapping up',
        category: NoteCategory.work,
        createdAt: baseTime.subtract(const Duration(minutes: 1)),
        updatedAt: baseTime.subtract(const Duration(minutes: 1)),
        isStarter: true,
      ),
      Note(
        id: ideasId,
        title: 'My Ideas',
        content: 'Jot down creative sparks, study topics, reading recommendations, or side-project plans before they slip away.',
        category: NoteCategory.ideas,
        createdAt: baseTime.subtract(const Duration(minutes: 2)),
        updatedAt: baseTime.subtract(const Duration(minutes: 2)),
        isStarter: true,
      ),
    ];
  }
}
