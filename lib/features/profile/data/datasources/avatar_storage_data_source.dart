import 'dart:io';

import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Contract for Firebase Storage access for profile avatars.
abstract class AvatarStorageDataSource {
  Future<String> uploadAvatar(String userId, File image);
}

class AvatarStorageDataSourceImpl implements AvatarStorageDataSource {
  final FirebaseStorage _storage;

  AvatarStorageDataSourceImpl({required FirebaseStorage storage})
    : _storage = storage;

  @override
  Future<String> uploadAvatar(String userId, File image) async {
    final reference = _storage.ref().child(
      '${FirestoreConstants.storageProfileImagePath}$userId',
    );
    await reference.putFile(image);
    return reference.getDownloadURL();
  }
}
