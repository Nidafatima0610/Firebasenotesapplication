import 'package:firebase_notes_application/core/errors/app_exception.dart';
import 'package:firebase_notes_application/core/errors/firebase_error_mapper.dart';
import 'package:firebase_notes_application/providers/auth_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the current UI action state for authentication requests.
@immutable
class AuthActionState {
  const AuthActionState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  static const AuthActionState idle = AuthActionState();
}

/// Coordinates authentication requests between UI screens and [AuthService].
class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => AuthActionState.idle;

  void clearFeedback() {
    if (state.errorMessage != null || state.successMessage != null) {
      state = AuthActionState(isLoading: state.isLoading);
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (state.isLoading) {
      return false;
    }
    state = const AuthActionState(isLoading: true);
    var completed = false;
    try {
      await ref
          .read(authServiceProvider)
          .signInWithEmailAndPassword(email: email, password: password);
      completed = true;
      state = AuthActionState.idle;
      return true;
    } on AppException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = AuthActionState(
        errorMessage: FirebaseErrorMapper.mapAuthException(error).message,
      );
      return false;
    } finally {
      if (!completed && state.isLoading) {
        state = AuthActionState(errorMessage: state.errorMessage);
      }
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) {
      return false;
    }
    state = const AuthActionState(isLoading: true);
    var completed = false;
    try {
      await ref
          .read(authServiceProvider)
          .registerWithEmailAndPassword(
            fullName: fullName,
            email: email,
            password: password,
          );
      completed = true;
      state = AuthActionState.idle;
      return true;
    } on AppException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = AuthActionState(
        errorMessage: FirebaseErrorMapper.mapAuthException(error).message,
      );
      return false;
    } finally {
      if (!completed && state.isLoading) {
        state = AuthActionState(errorMessage: state.errorMessage);
      }
    }
  }

  Future<bool> sendPasswordReset({required String email}) async {
    if (state.isLoading) {
      return false;
    }
    state = const AuthActionState(isLoading: true);
    try {
      await ref.read(authServiceProvider).sendPasswordResetEmail(email: email);
      state = AuthActionState(
        successMessage:
            'Password reset instructions have been sent to ${email.trim()}.',
      );
      return true;
    } on AppException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = AuthActionState(
        errorMessage: FirebaseErrorMapper.mapAuthException(error).message,
      );
      return false;
    } finally {
      if (state.isLoading) {
        state = AuthActionState(
          errorMessage: state.errorMessage,
          successMessage: state.successMessage,
        );
      }
    }
  }

  Future<bool> updateDisplayName({required String fullName}) async {
    if (state.isLoading) {
      return false;
    }
    state = const AuthActionState(isLoading: true);
    try {
      await ref.read(authServiceProvider).updateDisplayName(fullName: fullName);
      state = const AuthActionState(
        successMessage: 'Your profile name has been updated.',
      );
      return true;
    } on AppException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = AuthActionState(
        errorMessage: FirebaseErrorMapper.mapAuthException(error).message,
      );
      return false;
    } finally {
      if (state.isLoading) {
        state = AuthActionState(
          errorMessage: state.errorMessage,
          successMessage: state.successMessage,
        );
      }
    }
  }

  Future<bool> signOut() async {
    if (state.isLoading) {
      return false;
    }
    state = const AuthActionState(isLoading: true);
    try {
      await ref.read(authServiceProvider).signOut();
      state = AuthActionState.idle;
      return true;
    } on AppException catch (error) {
      state = AuthActionState(errorMessage: error.message);
      return false;
    } catch (error) {
      state = AuthActionState(
        errorMessage: FirebaseErrorMapper.mapAuthException(error).message,
      );
      return false;
    } finally {
      if (state.isLoading) {
        state = AuthActionState(errorMessage: state.errorMessage);
      }
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
