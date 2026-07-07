import 'package:chat_app/features/auth/domain/entities/app_user.dart';

abstract class AuthRepository {
  /// Emits the signed-in user (merging Firebase Auth identity with their
  /// Firestore profile document), or null when signed out.
  Stream<AppUser?> watchCurrentUser();

  Future<AppUser> signInWithEmailAndPassword(String email, String password);

  Future<AppUser> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  );

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> sendEmailVerification();

  Future<bool> reloadAndCheckEmailVerified();
}
