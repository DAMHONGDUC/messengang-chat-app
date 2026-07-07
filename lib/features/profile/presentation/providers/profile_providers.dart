import 'dart:async';
import 'dart:io';

import 'package:chat_app/core/providers/firebase_providers.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:chat_app/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:chat_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:chat_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final avatarStorageDataSourceProvider = Provider<AvatarStorageDataSource>((
  ref,
) {
  return AvatarStorageDataSourceImpl(
    storage: ref.watch(firebaseStorageProvider),
  );
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    avatarDataSource: ref.watch(avatarStorageDataSourceProvider),
    profileDataSource: ref.watch(userProfileRemoteDataSourceProvider),
  );
});

final avatarUploadControllerProvider =
    AsyncNotifierProvider.autoDispose<AvatarUploadController, String?>(
      AvatarUploadController.new,
    );

class AvatarUploadController extends AsyncNotifier<String?> {
  late final ProfileRepository _repository;

  @override
  FutureOr<String?> build() {
    _repository = ref.watch(profileRepositoryProvider);
    return null;
  }

  Future<void> upload(String userId, File image) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.updateAvatar(userId, image),
    );
  }
}
