import 'package:chat_app/core/widgets/user_avatar.dart';
import 'package:chat_app/features/chat/domain/entities/chat_room.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatListTile extends StatelessWidget {
  final ChatRoom room;
  final VoidCallback onTap;

  const ChatListTile({super.key, required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: UserAvatar(photoUrl: room.otherUser.photoUrl, radius: 25),
      title: Text(
        room.otherUser.name ?? room.otherUser.email ?? 'Unknown',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        room.lastMessageText ?? 'Say hello...',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: room.lastMessageTime == null
          ? null
          : Text(DateFormat.Hm().format(room.lastMessageTime!)),
    );
  }
}
