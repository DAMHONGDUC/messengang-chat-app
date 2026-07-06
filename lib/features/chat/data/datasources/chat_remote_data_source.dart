import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:chat_app/features/chat/data/models/chat_message_model.dart';
import 'package:chat_app/features/chat/data/models/chat_room_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Contract for the Firestore `room` and `message` collections.
abstract class ChatRemoteDataSource {
  Future<void> setRoom(String roomId, List<String> participantIds);

  Stream<List<ChatRoomModel>> watchRoomsForUser(String userId);

  Stream<List<ChatMessageModel>> watchMessages(String roomId);

  Future<void> addMessage(ChatMessageModel message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;

  ChatRemoteDataSourceImpl({required FirebaseFirestore firestore})
    : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection(FirestoreConstants.roomCollection);

  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection(FirestoreConstants.messageCollection);

  @override
  Future<void> setRoom(String roomId, List<String> participantIds) {
    return _rooms.doc(roomId).set({
      FirestoreConstants.roomIdRoom: roomId,
      FirestoreConstants.userIdRoom: participantIds,
    }, SetOptions(merge: true));
  }

  @override
  Stream<List<ChatRoomModel>> watchRoomsForUser(String userId) {
    return _rooms
        .where(FirestoreConstants.userIdRoom, arrayContains: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(ChatRoomModel.fromFirestore).toList(),
        );
  }

  @override
  Stream<List<ChatMessageModel>> watchMessages(String roomId) {
    return _messages
        .where(FirestoreConstants.roomIdMessage, isEqualTo: roomId)
        .orderBy(FirestoreConstants.timeMessage)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(ChatMessageModel.fromFirestore).toList(),
        );
  }

  @override
  Future<void> addMessage(ChatMessageModel message) async {
    final docId = message.sentAt.millisecondsSinceEpoch.toString();
    await _messages.doc(docId).set(message.toFirestore());
    await _rooms.doc(message.roomId).set({
      FirestoreConstants.lastMessageRoom: message.text,
      FirestoreConstants.lastMessageTimeRoom: Timestamp.fromDate(
        message.sentAt,
      ),
    }, SetOptions(merge: true));
  }
}
