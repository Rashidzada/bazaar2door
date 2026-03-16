import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String> uploadProductImage(File file, String productId) async {
    final ref = _storage.ref('products/$productId.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<String> uploadProfileImage(File file, String userId) async {
    final ref = _storage.ref('profiles/$userId.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
  }
}
