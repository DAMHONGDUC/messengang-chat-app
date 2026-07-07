import 'dart:async';

import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:chat_app/features/directory/data/repositories/user_directory_repository_impl.dart';
import 'package:chat_app/features/directory/domain/repositories/user_directory_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userDirectoryRepositoryProvider = Provider<UserDirectoryRepository>((
  ref,
) {
  return UserDirectoryRepositoryImpl(
    profileDataSource: ref.watch(userProfileRemoteDataSourceProvider),
  );
});

final userSearchControllerProvider =
    AsyncNotifierProvider.autoDispose<UserSearchController, List<AppUser>?>(
      UserSearchController.new,
    );

/// null state = no search performed yet; a non-null (possibly empty) list
/// means a search has completed.
class UserSearchController extends AsyncNotifier<List<AppUser>?> {
  late final UserDirectoryRepository _repository;

  @override
  FutureOr<List<AppUser>?> build() {
    _repository = ref.watch(userDirectoryRepositoryProvider);
    return null;
  }

  Future<void> search(String query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.searchUsersByName(query));
  }

  void reset() => state = const AsyncData(null);
}
