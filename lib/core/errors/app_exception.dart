/// Typed application exception carrying a user-friendly message and optional code.
class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => code == null ? message : '[$code] $message';
}

/// Exception specific to authentication operations.
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

/// Exception specific to Cloud Firestore note operations.
class NoteException extends AppException {
  const NoteException(super.message, {super.code});
}

/// Exception thrown when Firebase has not yet been configured via FlutterFire CLI.
class FirebaseNotConfiguredException extends AuthException {
  const FirebaseNotConfiguredException()
    : super(
        'Firebase is not configured yet. Run "flutterfire configure" to connect your Firebase project.',
        code: 'firebase-not-configured',
      );
}
