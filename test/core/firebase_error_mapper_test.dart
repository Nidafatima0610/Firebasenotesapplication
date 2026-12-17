import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirebaseErrorMapper', () {
    test('preserves existing AuthException instances', () {
      const original = FirebaseNotConfiguredException();
      final mapped = FirebaseErrorMapper.mapAuthException(original);
      expect(mapped, same(original));
      expect(mapped.code, 'firebase-not-configured');
    });

    test('maps common FirebaseAuthException codes to friendly messages', () {
      final invalidEmail = FirebaseErrorMapper.mapAuthException(
        FirebaseAuthException(code: 'invalid-email'),
      );
      expect(invalidEmail.message, 'Please enter a valid email address.');

      final invalidCredential = FirebaseErrorMapper.mapAuthException(
        FirebaseAuthException(code: 'invalid-credential'),
      );
      expect(
        invalidCredential.message,
        'The email or password you entered is incorrect.',
      );

      final emailInUse = FirebaseErrorMapper.mapAuthException(
        FirebaseAuthException(code: 'email-already-in-use'),
      );
      expect(
        emailInUse.message,
        'An account already exists with this email address. Try signing in instead.',
      );

      final tooMany = FirebaseErrorMapper.mapAuthException(
        FirebaseAuthException(code: 'too-many-requests'),
      );
      expect(
        tooMany.message,
        'Too many attempts were made. Please wait a moment and try again.',
      );

      final network = FirebaseErrorMapper.mapAuthException(
        FirebaseAuthException(code: 'network-request-failed'),
      );
      expect(
        network.message,
        'Network connection unavailable. Check your internet connection and try again.',
      );
    });

    test('maps generic FirebaseException codes cleanly', () {
      final permission = FirebaseErrorMapper.mapAuthException(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(
        permission.message,
        'Permission denied while accessing Cloud Firestore. Ensure you are signed in and Firestore security rules are published for your project.',
      );

      final timeout = FirebaseErrorMapper.mapAuthException(
        TimeoutException('Timed out'),
      );
      expect(timeout.code, 'timeout');
      expect(timeout.message, contains('timed out'));
    });
  });
}
