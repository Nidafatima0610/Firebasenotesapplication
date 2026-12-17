/// Canonical route paths and names used across NoteFlow's GoRouter setup.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String newNote = '/notes/new';
  static const String editNote = '/notes/:noteId';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String help = '/help';

  static String editNotePath(String noteId) => '/notes/$noteId';

  static const Set<String> publicAuthRoutes = {login, register, forgotPassword};
}
