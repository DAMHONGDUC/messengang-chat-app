import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';

/// Converts between the Firestore-shaped [UserModel] and the domain
/// [AppUser] entity.
class UserMapper {
  UserMapper._();

  static AppUser toEntity(UserModel model) {
    return AppUser(
      uid: model.uid,
      email: model.email,
      name: model.name,
      photoUrl: model.photo,
    );
  }

  static UserModel fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      name: user.name,
      photo: user.photoUrl,
    );
  }
}
