import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

import '../../../core/services/mock_services.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  return isDemo ? MockStorageService() : StorageService();
});

/// Current user's profile as a stream.
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(firestoreServiceProvider).userStream(user.uid).map((doc) {
        if (!doc.exists) return null;
        return UserModel.fromMap(doc.data()!);
      });
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Profile notifier for updates and image uploads.
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});

class ProfileState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  const ProfileState({this.isLoading = false, this.error, this.isSuccess = false});
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref _ref;

  ProfileNotifier(this._ref) : super(const ProfileState());

  FirestoreService get _db => _ref.read(firestoreServiceProvider);
  StorageService get _storage => _ref.read(storageServiceProvider);

  /// Update profile fields.
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    state = const ProfileState(isLoading: true);
    try {
      await _db.updateUser(uid, data);
      state = const ProfileState(isSuccess: true);
    } catch (e) {
      state = ProfileState(error: e.toString());
    }
  }

  /// Upload profile image and update user doc.
  Future<void> uploadProfileImage(String uid, File file) async {
    state = const ProfileState(isLoading: true);
    try {
      final url = await _storage.uploadProfileImage(uid, file);
      await _db.updateUser(uid, {'photoUrl': url});
      state = const ProfileState(isSuccess: true);
    } catch (e) {
      state = ProfileState(error: e.toString());
    }
  }

  /// Upload cover image and update user doc.
  Future<void> uploadCoverImage(String uid, File file) async {
    state = const ProfileState(isLoading: true);
    try {
      final url = await _storage.uploadCoverImage(uid, file);
      await _db.updateUser(uid, {'coverUrl': url});
      state = const ProfileState(isSuccess: true);
    } catch (e) {
      state = ProfileState(error: e.toString());
    }
  }

  void clearState() {
    state = const ProfileState();
  }
}
