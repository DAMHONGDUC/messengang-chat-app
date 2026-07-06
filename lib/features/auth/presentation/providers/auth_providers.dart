import 'dart:async';

import 'package:chat_app/core/providers/firebase_providers.dart';
import 'package:chat_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(auth: ref.watch(firebaseAuthProvider));
});

final userProfileRemoteDataSourceProvider =
    Provider<UserProfileRemoteDataSource>((ref) {
      return UserProfileRemoteDataSourceImpl(
        firestore: ref.watch(firestoreProvider),
      );
    });

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    authDataSource: ref.watch(authRemoteDataSourceProvider),
    profileDataSource: ref.watch(userProfileRemoteDataSourceProvider),
  );
});

/// The signed-in user (Firebase Auth identity + Firestore profile), or null.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).watchCurrentUser();
});

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  late final AuthRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(authRepositoryProvider);
  }

  Future<AppUser?> signIn(String email, String password) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.signInWithEmailAndPassword(
        email,
        password,
      );
      state = const AsyncData(null);
      return user;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<AppUser?> signUp(String email, String password, String name) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.signUpWithEmailAndPassword(
        email,
        password,
        name,
      );
      state = const AsyncData(null);
      return user;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<void> signOut() => _repository.signOut();

  Future<void> sendPasswordReset(String email) {
    return _repository.sendPasswordResetEmail(email);
  }
}

final verificationControllerProvider =
    AsyncNotifierProvider.autoDispose<VerificationController, bool>(
      VerificationController.new,
    );

class VerificationController extends AsyncNotifier<bool> {
  late final AuthRepository _repository;

  @override
  FutureOr<bool> build() {
    _repository = ref.watch(authRepositoryProvider);
    return false;
  }

  Future<void> sendVerificationEmail() {
    return _repository.sendEmailVerification();
  }

  Future<bool> checkVerified() async {
    state = const AsyncLoading();
    try {
      final verified = await _repository.reloadAndCheckEmailVerified();
      state = AsyncData(verified);
      return verified;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
