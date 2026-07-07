import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:chat_app/features/chat/domain/entities/chat_room.dart';

abstract class ChatRepository {
  /// Deterministic id for the 1:1 room between two user ids.
  String computeRoomId(String userIdA, String userIdB);

  /// Creates the room document if it doesn't already exist.
  Future<void> ensureRoomExists(String roomId, List<String> participantIds);

  /// The current user's chat rooms, each resolved with the other
  /// participant's profile and a last-message preview.
  Stream<List<ChatRoom>> watchRoomsForUser(String userId);

  Stream<List<ChatMessage>> watchMessages(String roomId);

  Future<void> sendMessage(ChatMessage message);
}
