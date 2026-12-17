import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:flutter/foundation.dart';

/// Contract for persisting and observing NoteFlow user profile records.
abstract class UserProfileService {
  Future<void> upsertUserProfile(AppUser user);
  Future<AppUser?> fetchUserProfile(String uid);
  Stream<AppUser?> watchUserProfile(String uid);
}

/// Cloud Firestore implementation of [UserProfileService].
class FirestoreUserService implements UserProfileService {
  const FirestoreUserService(this._firestore);

  final FirebaseFirestore? _firestore;

  CollectionReference<Map<String, dynamic>>? get _usersRef =>
      _firestore?.collection(AppConstants.usersCollection);

  @override
  Future<void> upsertUserProfile(AppUser user) async {
    final ref = _usersRef;
    if (ref == null) {
      return;
    }

    try {
      final docRef = ref.doc(user.uid);
      final payload = <String, dynamic>{
        'uid': user.uid,
        'email': user.email,
        'fullName': user.fullName,
        'updatedAt': FieldValue.serverTimestamp(),
        if (user.createdAt != null)
          'createdAt': Timestamp.fromDate(user.createdAt!),
      };

      await docRef
          .set(payload, SetOptions(merge: true))
          .timeout(const Duration(seconds: 6));
    } on TimeoutException {
      debugPrint('NoteFlow Firestore profile sync timed out; continuing.');
    } on FirebaseException catch (error) {
      // Keep auth registration resilient if Firestore database or security rules
      // have not been provisioned yet during initial project setup.
      debugPrint(
        'NoteFlow Firestore profile sync skipped (${error.code}): ${error.message}',
      );
    }
  }

  @override
  Future<AppUser?> fetchUserProfile(String uid) async {
    final ref = _usersRef;
    if (ref == null) {
      return null;
    }

    try {
      final doc = await ref.doc(uid).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        return null;
      }
      return AppUser.fromMap(data, uid: doc.id);
    } on FirebaseException catch (error) {
      debugPrint(
        'NoteFlow Firestore profile fetch skipped (${error.code}): ${error.message}',
      );
      return null;
    }
  }

  @override
  Stream<AppUser?> watchUserProfile(String uid) {
    final ref = _usersRef;
    if (ref == null) {
      return Stream<AppUser?>.value(null);
    }

    return ref
        .doc(uid)
        .snapshots()
        .map((doc) {
          final data = doc.data();
          if (!doc.exists || data == null) {
            return null;
          }
          return AppUser.fromMap(data, uid: doc.id);
        })
        .handleError((Object error) {
          debugPrint('NoteFlow Firestore profile stream error: $error');
        });
  }
}
