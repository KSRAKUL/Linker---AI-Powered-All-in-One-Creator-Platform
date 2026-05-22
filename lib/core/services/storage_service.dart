import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../constants/firebase_constants.dart';

/// Firebase Storage file upload service.
class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  /// Upload profile image, returns download URL.
  Future<String> uploadProfileImage(String userId, File file) async {
    final ref = _storage
        .ref()
        .child(FirebaseConstants.profileImagesPath)
        .child('$userId.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Upload cover image, returns download URL.
  Future<String> uploadCoverImage(String userId, File file) async {
    final ref = _storage
        .ref()
        .child(FirebaseConstants.coverImagesPath)
        .child('$userId.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Upload product file, returns download URL.
  Future<String> uploadProductFile(String productId, File file, String extension) async {
    final ref = _storage
        .ref()
        .child(FirebaseConstants.productFilesPath)
        .child('$productId.$extension');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  /// Delete a file by its full storage URL.
  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // File may already be deleted
    }
  }
}
