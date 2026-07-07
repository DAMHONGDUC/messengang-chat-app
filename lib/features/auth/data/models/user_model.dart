import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Raw shape of a `user` collection document. Knows how to talk to
/// Firestore; has no notion of the [AppUser] domain entity.
class UserModel {
  final String uid;
  final String? email;
  final String? name;
  final String? photo;

  const UserModel({required this.uid, this.email, this.name, this.photo});

  Map<String, dynamic> toFirestore() {
    return {
      FirestoreConstants.idUser: uid,
      FirestoreConstants.emailUser: email,
      FirestoreConstants.nameUser: name,
      FirestoreConstants.photoUser: photo,
    };
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String uid,
    String? fallbackEmail,
  }) {
    final data = doc.data();
    return UserModel(
      uid: uid,
      email: data?[FirestoreConstants.emailUser] as String? ?? fallbackEmail,
      name: data?[FirestoreConstants.nameUser] as String?,
      photo: data?[FirestoreConstants.photoUser] as String?,
    );
  }
}
