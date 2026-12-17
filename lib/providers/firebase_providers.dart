import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_notes_application/core/firebase/firebase_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the startup initialization result of Firebase Core.
final firebaseInitStatusProvider = Provider<FirebaseInitStatus>((ref) {
  return const FirebaseInitStatus(
    isInitialized: false,
    errorMessage:
        'Firebase initialization status has not been provided at startup.',
  );
});

/// Provides [FirebaseAuth.instance] when Firebase Core is configured.
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  final status = ref.watch(firebaseInitStatusProvider);
  if (!status.isInitialized) {
    return null;
  }
  return FirebaseAuth.instance;
});

/// Provides [FirebaseFirestore.instance] when Firebase Core is configured.
final firebaseFirestoreProvider = Provider<FirebaseFirestore?>((ref) {
  final status = ref.watch(firebaseInitStatusProvider);
  if (!status.isInitialized) {
    return null;
  }
  return FirebaseFirestore.instance;
});
