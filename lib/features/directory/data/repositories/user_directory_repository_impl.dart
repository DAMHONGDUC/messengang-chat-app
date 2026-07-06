import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/auth/data/mappers/user_mapper.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/directory/domain/repositories/user_directory_repository.dart';

class UserDirectoryRepositoryImpl implements UserDirectoryRepository {
  final UserProfileRemoteDataSource _profileDataSource;

  UserDirectoryRepositoryImpl({
    required UserProfileRemoteDataSource profileDataSource,
  }) : _profileDataSource = profileDataSource;

  @override
  Future<List<AppUser>> searchUsersByName(String query) async {
    final models = await _profileDataSource.searchByName(query);
    return models.map(UserMapper.toEntity).toList();
  }
}
