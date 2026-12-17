import 'package:firebase_notes_application/app.dart';
import 'package:firebase_notes_application/core/constants/app_constants.dart';
import 'package:firebase_notes_application/core/firebase/firebase_initializer.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:firebase_notes_application/providers/firebase_providers.dart';
import 'package:firebase_notes_application/providers/preferences_providers.dart';
import 'package:firebase_notes_application/services/auth_service.dart';
import 'package:firebase_notes_application/services/user_firestore_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SmokeAuthService implements AuthService {
  @override
  Stream<AppUser?> authStateChanges() => Stream<AppUser?>.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> sendPasswordResetEmail({required String email}) =>
      throw UnimplementedError();

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AppUser> updateDisplayName({required String fullName}) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

class _SmokeProfileService implements UserProfileService {
  @override
  Future<AppUser?> fetchUserProfile(String uid) async => null;

  @override
  Future<void> upsertUserProfile(AppUser user) async {}

  @override
  Stream<AppUser?> watchUserProfile(String uid) => Stream<AppUser?>.value(null);
}

void main() {
  testWidgets(
    'NoteFlowApp renders Splash screen and transitions to Onboarding',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            firebaseInitStatusProvider.overrideWithValue(
              FirebaseInitStatus.ready,
            ),
            sharedPreferencesProvider.overrideWithValue(prefs),
            authServiceProvider.overrideWithValue(_SmokeAuthService()),
            userProfileServiceProvider.overrideWithValue(
              _SmokeProfileService(),
            ),
          ],
          child: const NoteFlowApp(),
        ),
      );

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.tagline), findsOneWidget);

      await tester.pump(AppConstants.splashMinDuration);
      await tester.pumpAndSettle();

      expect(
        find.text('A calm space built for your best thinking'),
        findsOneWidget,
      );
    },
  );
}
