import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';

/// Maps Firebase and platform exceptions into clear, user-friendly [AuthException]s.
abstract final class FirebaseErrorMapper {
  static AuthException mapAuthException(Object error) {
    if (error is AuthException) {
      return error;
    }

    if (error is TimeoutException) {
      return const AuthException(
        'Authentication timed out. Please check your internet connection and try again.',
        code: 'timeout',
      );
    }

    if (error is FirebaseAuthException) {
      return AuthException(
        _messageForAuthCode(error.code, fallback: error.message),
        code: error.code,
      );
    }

    if (error is FirebaseException) {
      return AuthException(
        _messageForFirebaseCode(error.code, fallback: error.message),
        code: error.code,
      );
    }

    return const AuthException(
      'Something went wrong while contacting the authentication service. Please try again.',
      code: 'unknown',
    );
  }

  static String _messageForAuthCode(String code, {String? fallback}) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support for assistance.';
      case 'user-not-found':
        return 'No NoteFlow account was found for that email address.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'The email or password you entered is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists with this email address. Try signing in instead.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Authentication yet.';
      case 'weak-password':
        return 'Please choose a stronger password with at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts were made. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network connection unavailable. Check your internet connection and try again.';
      case 'requires-recent-login':
        return 'Please sign in again before completing this sensitive action.';
      case 'missing-email':
        return 'Please enter your email address.';
      case 'channel-error':
        return 'Please fill in all required fields and try again.';
      default:
        return fallback?.trim().isNotEmpty == true
            ? fallback!
            : 'Authentication failed. Please check your details and try again.';
    }
  }

  static NoteException mapNoteException(Object error) {
    if (error is NoteException) {
      return error;
    }

    if (error is AppException) {
      return NoteException(error.message, code: error.code);
    }

    if (error is TimeoutException) {
      return const NoteException(
        'Syncing timed out. Please check your internet connection and try again.',
        code: 'timeout',
      );
    }

    if (error is FirebaseException) {
      return NoteException(
        _messageForFirebaseCode(error.code, fallback: error.message),
        code: error.code,
      );
    }

    return const NoteException(
      'Unable to complete note operation right now. Please try again.',
      code: 'unknown',
    );
  }

  static String _messageForFirebaseCode(String code, {String? fallback}) {
    switch (code) {
      case 'permission-denied':
        return 'Permission denied while accessing Cloud Firestore. Ensure you are signed in and Firestore security rules are published for your project.';
      case 'unavailable':
        return 'Cloud Firestore is currently offline or unreachable. Your changes cannot sync until connection returns.';
      case 'deadline-exceeded':
        return 'The request timed out. Please check your internet connection and try again.';
      case 'not-found':
        return 'This note could not be found. It may have been deleted.';
      case 'unauthenticated':
        return 'Your session expired. Please sign in again to manage your notes.';
      case 'no-app':
      case 'not-initialized':
        return 'Firebase is not initialized. Run "flutterfire configure" to connect your project.';
      default:
        return fallback?.trim().isNotEmpty == true
            ? fallback!
            : 'A cloud service error occurred. Please try again.';
    }
  }
}
