import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:firebase_notes_application/services/user_firestore_service.dart';

/// Contract defining all authentication operations for NoteFlow.
abstract class AuthService {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;

  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({required String email});

  Future<AppUser> updateDisplayName({required String fullName});

  Future<void> signOut();
}

/// Firebase Authentication implementation of [AuthService].
class FirebaseAuthService implements AuthService {
  const FirebaseAuthService({
    required FirebaseAuth? firebaseAuth,
    required UserProfileService userProfileService,
  }) : this._(firebaseAuth, userProfileService);

  const FirebaseAuthService._(this._firebaseAuth, this._userProfileService);

  final FirebaseAuth? _firebaseAuth;
  final UserProfileService _userProfileService;

  FirebaseAuth _requireAuth() {
    final auth = _firebaseAuth;
    if (auth == null) {
      throw const FirebaseNotConfiguredException();
    }
    return auth;
  }

  static const Duration _authTimeout = Duration(seconds: 15);

  @override
  Stream<AppUser?> authStateChanges() {
    final auth = _firebaseAuth;
    if (auth == null) {
      return Stream<AppUser?>.value(null);
    }
    return auth.userChanges().map(_mapFirebaseUser);
  }

  @override
  AppUser? get currentUser => _mapFirebaseUser(_firebaseAuth?.currentUser);

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    try {
      final credential = await auth
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(_authTimeout);
      final user = credential.user ?? auth.currentUser;
      if (user == null) {
        throw const AuthException(
          'Unable to complete sign-in. Please try again.',
          code: 'missing-user',
        );
      }
      return _mapFirebaseUser(user)!;
    } catch (error) {
      throw FirebaseErrorMapper.mapAuthException(error);
    }
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    try {
      final credential = await auth
          .createUserWithEmailAndPassword(
            email: trimmedEmail,
            password: password,
          )
          .timeout(_authTimeout);

      final createdUser = credential.user;
      if (createdUser == null) {
        throw const AuthException(
          'Account could not be created. Please try again.',
          code: 'missing-user',
        );
      }

      await createdUser.updateDisplayName(trimmedName).timeout(_authTimeout);
      await createdUser.reload().timeout(_authTimeout);

      final refreshedUser = auth.currentUser ?? createdUser;
      final appUser = AppUser(
        uid: refreshedUser.uid,
        email: refreshedUser.email ?? trimmedEmail,
        fullName: refreshedUser.displayName?.trim().isNotEmpty == true
            ? refreshedUser.displayName!.trim()
            : trimmedName,
        createdAt: refreshedUser.metadata.creationTime ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _userProfileService.upsertUserProfile(appUser);
      return appUser;
    } catch (error) {
      throw FirebaseErrorMapper.mapAuthException(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    final auth = _requireAuth();
    try {
      await auth
          .sendPasswordResetEmail(email: email.trim())
          .timeout(_authTimeout);
    } catch (error) {
      throw FirebaseErrorMapper.mapAuthException(error);
    }
  }

  @override
  Future<AppUser> updateDisplayName({required String fullName}) async {
    final auth = _requireAuth();
    final user = auth.currentUser;
    if (user == null) {
      throw const AuthException(
        'Please sign in again to update your profile.',
        code: 'unauthenticated',
      );
    }

    final trimmedName = fullName.trim();
    try {
      await user.updateDisplayName(trimmedName).timeout(_authTimeout);
      await user.reload().timeout(_authTimeout);
      final refreshed = auth.currentUser ?? user;
      final appUser = AppUser(
        uid: refreshed.uid,
        email: refreshed.email ?? '',
        fullName: refreshed.displayName?.trim().isNotEmpty == true
            ? refreshed.displayName!.trim()
            : trimmedName,
        createdAt: refreshed.metadata.creationTime,
        updatedAt: DateTime.now(),
      );
      await _userProfileService.upsertUserProfile(appUser);
      return appUser;
    } catch (error) {
      throw FirebaseErrorMapper.mapAuthException(error);
    }
  }

  @override
  Future<void> signOut() async {
    final auth = _firebaseAuth;
    if (auth == null) {
      return;
    }
    try {
      await auth.signOut().timeout(_authTimeout);
    } catch (error) {
      throw FirebaseErrorMapper.mapAuthException(error);
    }
  }

  AppUser? _mapFirebaseUser(User? user) {
    if (user == null) {
      return null;
    }
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      fullName: user.displayName ?? '',
      createdAt: user.metadata.creationTime,
      updatedAt: user.metadata.lastSignInTime,
    );
  }
}
