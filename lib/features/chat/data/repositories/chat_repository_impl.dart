import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/auth/data/mappers/user_mapper.dart';
import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/mappers/chat_mapper.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:chat_app/features/chat/domain/entities/chat_room.dart';
import 'package:chat_app/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _chatDataSource;
  final UserProfileRemoteDataSource _profileDataSource;

  ChatRepositoryImpl({
    required ChatRemoteDataSource chatDataSource,
    required UserProfileRemoteDataSource profileDataSource,
  }) : _chatDataSource = chatDataSource,
       _profileDataSource = profileDataSource;

  @override
  String computeRoomId(String userIdA, String userIdB) {
    final ids = [userIdA, userIdB]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  Future<void> ensureRoomExists(String roomId, List<String> participantIds) {
    return _chatDataSource.setRoom(roomId, participantIds);
  }

  @override
  Stream<List<ChatRoom>> watchRoomsForUser(String userId) {
    return _chatDataSource.watchRoomsForUser(userId).asyncMap((models) async {
      final rooms = await Future.wait(
        models.map((model) async {
          final otherUserId = model.participantIds.firstWhere(
            (id) => id != userId,
            orElse: () => userId,
          );
          final otherUserModel = await _profileDataSource.getUser(otherUserId);
          return ChatMapper.roomToEntity(
            model,
            UserMapper.toEntity(otherUserModel),
          );
        }),
      );

      rooms.sort((a, b) {
        final aTime = a.lastMessageTime;
        final bTime = b.lastMessageTime;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return rooms;
    });
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String roomId) {
    return _chatDataSource
        .watchMessages(roomId)
        .map((models) => models.map(ChatMapper.messageToEntity).toList());
  }

  @override
  Future<void> sendMessage(ChatMessage message) {
    return _chatDataSource.addMessage(ChatMapper.messageFromEntity(message));
  }
}
