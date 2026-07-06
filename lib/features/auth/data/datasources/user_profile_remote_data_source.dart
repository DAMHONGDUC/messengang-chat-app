import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:chat_app/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Contract for the Firestore `user` collection. Shared by any feature
/// that needs to read or write a user's profile document.
abstract class UserProfileRemoteDataSource {
  Future<UserModel> getUser(String uid);

  Stream<UserModel> watchUser(String uid, {String? fallbackEmail});

  Future<void> createUser(UserModel user);

  Future<void> updatePhoto(String uid, String photoUrl);

  Future<List<UserModel>> searchByName(String query);
}

class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserProfileRemoteDataSourceImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreConstants.userCollection);

  @override
  Future<UserModel> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    return UserModel.fromFirestore(doc, uid: uid);
  }

  @override
  Stream<UserModel> watchUser(String uid, {String? fallbackEmail}) {
    return _users
        .doc(uid)
        .snapshots()
        .map(
          (doc) => UserModel.fromFirestore(
            doc,
            uid: uid,
            fallbackEmail: fallbackEmail,
          ),
        );
  }

  @override
  Future<void> createUser(UserModel user) {
    return _users.doc(user.uid).set(user.toFirestore());
  }

  @override
  Future<void> updatePhoto(String uid, String photoUrl) {
    return _users.doc(uid).update({FirestoreConstants.photoUser: photoUrl});
  }

  @override
  Future<List<UserModel>> searchByName(String query) async {
    final snapshot = await _users
        .where(FirestoreConstants.nameUser, isGreaterThanOrEqualTo: query)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromFirestore(doc, uid: doc.id))
        .toList();
  }
}
