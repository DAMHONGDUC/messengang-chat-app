import 'package:chat_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late UserProfileRemoteDataSource profileDataSource;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      profileDataSource = UserProfileRemoteDataSourceImpl(firestore: firestore);
    });

    test(
      'signUpWithEmailAndPassword creates a Firestore profile document',
      () async {
        final authDataSource = AuthRemoteDataSourceImpl(
          auth: MockFirebaseAuth(),
        );
        final repository = AuthRepositoryImpl(
          authDataSource: authDataSource,
          profileDataSource: profileDataSource,
        );

        final user = await repository.signUpWithEmailAndPassword(
          'new@example.com',
          'password1',
          'New User',
        );

        expect(user.email, 'new@example.com');
        expect(user.name, 'New User');

        final doc = await firestore.collection('user').doc(user.uid).get();
        expect(doc.data()!['name'], 'New User');
      },
    );

    test('watchCurrentUser emits null when signed out', () async {
      final authDataSource = AuthRemoteDataSourceImpl(
        auth: MockFirebaseAuth(signedIn: false),
      );
      final repository = AuthRepositoryImpl(
        authDataSource: authDataSource,
        profileDataSource: profileDataSource,
      );

      final user = await repository.watchCurrentUser().first;
      expect(user, isNull);
    });

    test(
      'watchCurrentUser merges the Firebase identity with the profile doc',
      () async {
        final mockUser = MockUser(
          uid: 'uid-123',
          email: 'signed-in@example.com',
        );
        final authDataSource = AuthRemoteDataSourceImpl(
          auth: MockFirebaseAuth(signedIn: true, mockUser: mockUser),
        );
        final repository = AuthRepositoryImpl(
          authDataSource: authDataSource,
          profileDataSource: profileDataSource,
        );

        await firestore.collection('user').doc('uid-123').set({
          'id': 'uid-123',
          'email': 'signed-in@example.com',
          'name': 'Signed In User',
          'photo': '',
        });

        final user = await repository.watchCurrentUser().first;
        expect(user?.uid, 'uid-123');
        expect(user?.name, 'Signed In User');
      },
    );
  });
}
