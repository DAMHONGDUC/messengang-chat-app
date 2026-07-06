import 'dart:io';

abstract class ProfileRepository {
  /// Uploads [image] as the avatar for [userId] and updates their profile
  /// document, returning the new download URL.
  Future<String> updateAvatar(String userId, File image);
}
