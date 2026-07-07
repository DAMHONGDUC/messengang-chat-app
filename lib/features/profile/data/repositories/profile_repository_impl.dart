import 'dart:io';

import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:chat_app/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final AvatarStorageDataSource _avatarDataSource;
  final UserProfileRemoteDataSource _profileDataSource;

  ProfileRepositoryImpl({
    required AvatarStorageDataSource avatarDataSource,
    required UserProfileRemoteDataSource profileDataSource,
  }) : _avatarDataSource = avatarDataSource,
       _profileDataSource = profileDataSource;

  @override
  Future<String> updateAvatar(String userId, File image) async {
    final url = await _avatarDataSource.uploadAvatar(userId, image);
    await _profileDataSource.updatePhoto(userId, url);
    return url;
  }
}
