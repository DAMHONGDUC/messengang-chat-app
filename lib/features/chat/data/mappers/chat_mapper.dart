import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/chat/data/models/chat_message_model.dart';
import 'package:chat_app/features/chat/data/models/chat_room_model.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:chat_app/features/chat/domain/entities/chat_room.dart';

/// Converts between the Firestore-shaped chat models and the domain
/// entities.
class ChatMapper {
  ChatMapper._();

  static ChatMessage messageToEntity(ChatMessageModel model) {
    return ChatMessage(
      roomId: model.roomId,
      fromUserId: model.fromUserId,
      text: model.text,
      type: model.type,
      sentAt: model.sentAt,
    );
  }

  static ChatMessageModel messageFromEntity(ChatMessage message) {
    return ChatMessageModel(
      roomId: message.roomId,
      fromUserId: message.fromUserId,
      text: message.text,
      type: message.type,
      sentAt: message.sentAt,
    );
  }

  static ChatRoom roomToEntity(ChatRoomModel model, AppUser otherUser) {
    return ChatRoom(
      id: model.id,
      otherUser: otherUser,
      lastMessageText: model.lastMessage,
      lastMessageTime: model.lastMessageTime,
    );
  }
}
