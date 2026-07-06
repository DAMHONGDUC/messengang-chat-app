import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Raw shape of a `message` collection document. Knows how to talk to
/// Firestore; has no notion of the [ChatMessage] domain entity.
class ChatMessageModel {
  final String roomId;
  final String fromUserId;
  final String text;
  final String type;
  final DateTime sentAt;

  const ChatMessageModel({
    required this.roomId,
    required this.fromUserId,
    required this.text,
    required this.sentAt,
    required this.type,
  });

  Map<String, dynamic> toFirestore() {
    return {
      FirestoreConstants.roomIdMessage: roomId,
      FirestoreConstants.fromUserMessage: fromUserId,
      FirestoreConstants.textMessage: text,
      FirestoreConstants.typeMessage: type,
      FirestoreConstants.timeMessage: Timestamp.fromDate(sentAt),
    };
  }

  factory ChatMessageModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final rawTime = data[FirestoreConstants.timeMessage];
    final sentAt = rawTime is Timestamp
        ? rawTime.toDate()
        : DateTime.tryParse(rawTime.toString()) ?? DateTime.now();

    return ChatMessageModel(
      roomId: data[FirestoreConstants.roomIdMessage] as String,
      fromUserId: data[FirestoreConstants.fromUserMessage] as String,
      text: data[FirestoreConstants.textMessage] as String,
      type: data[FirestoreConstants.typeMessage] as String? ?? 'text',
      sentAt: sentAt,
    );
  }
}
