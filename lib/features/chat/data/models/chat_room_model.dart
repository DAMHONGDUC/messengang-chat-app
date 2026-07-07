import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Raw shape of a `room` collection document.
class ChatRoomModel {
  final String id;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageTime;

  const ChatRoomModel({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageTime,
  });

  factory ChatRoomModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final lastMessageTime =
        data[FirestoreConstants.lastMessageTimeRoom] as Timestamp?;
    return ChatRoomModel(
      id: doc.id,
      participantIds: List<String>.from(
        data[FirestoreConstants.userIdRoom] as List,
      ),
      lastMessage: data[FirestoreConstants.lastMessageRoom] as String?,
      lastMessageTime: lastMessageTime?.toDate(),
    );
  }
}
