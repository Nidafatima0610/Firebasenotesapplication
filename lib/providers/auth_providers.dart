import 'package:firebase_notes_application/models/app_user.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/services/auth_service.dart';
import 'package:firebase_notes_application/services/user_firestore_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the Cloud Firestore user profile service.
final userProfileServiceProvider = Provider<UserProfileService>((ref) {
  return FirestoreUserService(ref.watch(firebaseFirestoreProvider));
});

/// Provides the active [AuthService] implementation.
final authServiceProvider = Provider<AuthService>((ref) {
  return FirebaseAuthService(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    userProfileService: ref.watch(userProfileServiceProvider),
  );
});

/// Emits the signed-in [AppUser] or `null` whenever Firebase Auth state changes.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

/// Merges Firebase Auth session info with Cloud Firestore profile data when available.
final currentUserProfileProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null || uid.trim().isEmpty) {
    return Stream<AppUser?>.value(null);
  }

  final profileService = ref.watch(userProfileServiceProvider);
  return profileService.watchUserProfile(uid).map((firestoreUser) {
    final authUser = ref.read(authStateProvider).value;
    if (firestoreUser == null) {
      return authUser;
    }
    if (authUser == null) {
      return firestoreUser;
    }
    return authUser.copyWith(
      fullName: firestoreUser.fullName.trim().isNotEmpty
          ? firestoreUser.fullName
          : authUser.fullName,
      createdAt: firestoreUser.createdAt ?? authUser.createdAt,
      updatedAt: firestoreUser.updatedAt ?? authUser.updatedAt,
    );
  });
}, retry: (_, _) => null);
