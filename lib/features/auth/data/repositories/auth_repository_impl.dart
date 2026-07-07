import 'dart:async';

import 'package:chat_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/auth/data/mappers/user_mapper.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _authDataSource;
  final UserProfileRemoteDataSource _profileDataSource;

  AuthRepositoryImpl({
    required AuthRemoteDataSource authDataSource,
    required UserProfileRemoteDataSource profileDataSource,
  }) : _authDataSource = authDataSource,
       _profileDataSource = profileDataSource;

  @override
  Stream<AppUser?> watchCurrentUser() {
    late final StreamController<AppUser?> controller;
    StreamSubscription<User?>? authSub;
    StreamSubscription<UserModel>? profileSub;

    controller = StreamController<AppUser?>.broadcast(
      onListen: () {
        authSub = _authDataSource.authStateChanges().listen((user) {
          profileSub?.cancel();
          if (user == null) {
            controller.add(null);
            return;
          }
          profileSub = _profileDataSource
              .watchUser(user.uid, fallbackEmail: user.email)
              .listen((model) => controller.add(UserMapper.toEntity(model)));
        });
      },
      onCancel: () {
        authSub?.cancel();
        profileSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<AppUser> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final user = await _authDataSource.signInWithEmailAndPassword(
      email,
      password,
    );
    final model = await _profileDataSource.getUser(user.uid);
    return UserMapper.toEntity(model);
  }

  @override
  Future<AppUser> signUpWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    final user = await _authDataSource.createUserWithEmailAndPassword(
      email,
      password,
    );
    final model = UserModel(uid: user.uid, email: user.email, name: name);
    await _profileDataSource.createUser(model);
    return UserMapper.toEntity(model);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _authDataSource.sendPasswordResetEmail(email);
  }

  @override
  Future<void> signOut() => _authDataSource.signOut();

  @override
  Future<void> sendEmailVerification() {
    return _authDataSource.sendEmailVerification();
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() {
    return _authDataSource.reloadAndCheckEmailVerified();
  }
}
