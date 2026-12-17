/// Application-wide static configuration and copy constants for NoteFlow.
abstract final class AppConstants {
  static const String appName = 'NoteFlow';
  static const String appVersion = '1.0.0';
  static const String tagline = 'Your Notes. Your Space. Always in Sync.';
  static const String supportEmail = 'support@noteflow.app';

  /// Firestore collection names prepared for Phase 1 & Phase 2.
  static const String usersCollection = 'users';
  static const String notesCollection = 'notes';

  /// Minimum duration the splash branding remains visible during startup.
  static const Duration splashMinDuration = Duration(milliseconds: 1100);

  /// Layout constraints for responsive surfaces.
  static const double maxAuthCardWidth = 460;
  static const double maxContentWidth = 1120;
  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1080;
}
