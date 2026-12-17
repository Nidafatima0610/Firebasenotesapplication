import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notes_application/firebase_options.dart';
import 'package:flutter/foundation.dart';

/// Represents the startup initialization state of Firebase Core.
@immutable
class FirebaseInitStatus {
  const FirebaseInitStatus({required this.isInitialized, this.errorMessage});

  final bool isInitialized;
  final String? errorMessage;

  static const FirebaseInitStatus ready = FirebaseInitStatus(
    isInitialized: true,
  );
}

/// Safely initializes Firebase using FlutterFire-generated options.
abstract final class FirebaseInitializer {
  static Future<FirebaseInitStatus> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseInitStatus.ready;
      }

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return FirebaseInitStatus.ready;
    } on UnsupportedError catch (error) {
      debugPrint('NoteFlow Firebase setup pending: ${error.message}');
      return FirebaseInitStatus(
        isInitialized: false,
        errorMessage: error.message,
      );
    } on FirebaseException catch (error) {
      debugPrint('NoteFlow Firebase initialization failed: ${error.message}');
      return FirebaseInitStatus(
        isInitialized: false,
        errorMessage: error.message ?? 'Firebase initialization failed.',
      );
    } catch (error) {
      debugPrint('NoteFlow unexpected Firebase startup error: $error');
      return FirebaseInitStatus(
        isInitialized: false,
        errorMessage: error.toString(),
      );
    }
  }
}
