import 'package:chat_app/features/auth/domain/entities/app_user.dart';

abstract class UserDirectoryRepository {
  Future<List<AppUser>> searchUsersByName(String query);
}
