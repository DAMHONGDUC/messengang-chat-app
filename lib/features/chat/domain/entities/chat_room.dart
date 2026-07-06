import 'package:chat_app/features/auth/domain/entities/app_user.dart';

class ChatRoom {
  final String id;
  final AppUser otherUser;
  final String? lastMessageText;
  final DateTime? lastMessageTime;

  const ChatRoom({
    required this.id,
    required this.otherUser,
    this.lastMessageText,
    this.lastMessageTime,
  });
}
