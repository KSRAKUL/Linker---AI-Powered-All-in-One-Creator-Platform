import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/user_model.dart';

import '../../../core/services/mock_services.dart';

// ── Demo Mode / Offline Fallback Provider ──
final demoModeProvider = StateProvider<bool>((ref) {
  return !isFirebaseInitialized;
});

// ── Service providers ──
final authServiceProvider = Provider<AuthService>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return isDemo ? MockAuthService() : AuthService();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return isDemo ? MockFirestoreService() : FirestoreService();
});

// ── Auth state stream ──
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── Auth notifier ──
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  const AuthState({this.isLoading = false, this.error, this.isSuccess = false});

  AuthState copyWith({bool? isLoading, String? error, bool? isSuccess}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AuthState());

  AuthService get _authService => _ref.read(authServiceProvider);
  FirestoreService get _firestoreService => _ref.read(firestoreServiceProvider);

  /// Sign up with email/password and create user document.
  Future<void> signUp({
    required String name,
    required String email,
    required String username,
    required String password,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      // Check username availability
      final available = await _firestoreService.isUsernameAvailable(username);
      if (!available) {
        state = const AuthState(error: 'Username is already taken');
        return;
      }

      final cred = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );

      if (cred.user != null) {
        await _authService.updateDisplayName(name);
        final user = UserModel(
          uid: cred.user!.uid,
          username: username.toLowerCase(),
          displayName: name,
          createdAt: DateTime.now(),
        );
        await _firestoreService.createUser(cred.user!.uid, user.toMap());
        state = const AuthState(isSuccess: true);
      }
    } on FirebaseAuthException catch (e) {
      state = AuthState(error: _mapAuthError(e.code));
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// Sign in with email/password.
  Future<void> signIn({required String email, required String password}) async {
    state = const AuthState(isLoading: true);
    try {
      await _authService.signInWithEmail(email: email, password: password);
      state = const AuthState(isSuccess: true);
    } on FirebaseAuthException catch (e) {
      state = AuthState(error: _mapAuthError(e.code));
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// Sign in with Google.
  Future<void> signInWithGoogle() async {
    state = const AuthState(isLoading: true);
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred?.user != null) {
        // Check if user exists in Firestore
        final existing = await _firestoreService.getUser(cred!.user!.uid);
        if (existing == null) {
          final user = UserModel(
            uid: cred.user!.uid,
            username: cred.user!.uid.substring(0, 8).toLowerCase(),
            displayName: cred.user!.displayName ?? 'User',
            photoUrl: cred.user!.photoURL ?? '',
            createdAt: DateTime.now(),
          );
          await _firestoreService.createUser(cred.user!.uid, user.toMap());
        }
        state = const AuthState(isSuccess: true);
      } else {
        state = const AuthState();
      }
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// Send password reset email.
  Future<void> resetPassword(String email) async {
    state = const AuthState(isLoading: true);
    try {
      await _authService.sendPasswordReset(email);
      state = const AuthState(isSuccess: true);
    } on FirebaseAuthException catch (e) {
      state = AuthState(error: _mapAuthError(e.code));
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    await _authService.signOut();
    state = const AuthState();
  }

  /// Clear errors.
  void clearError() {
    state = const AuthState();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email is already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
