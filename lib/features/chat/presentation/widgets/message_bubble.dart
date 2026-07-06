import 'package:chat_app/core/widgets/user_avatar.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;
  final String? senderPhotoUrl;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.senderPhotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
      ),
      decoration: BoxDecoration(
        color: isMine ? colorScheme.primary : colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message.text,
            style: TextStyle(
              color: isMine ? colorScheme.onPrimary : colorScheme.onSurface,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat.Hm().format(message.sentAt),
            style: TextStyle(
              color: (isMine ? colorScheme.onPrimary : colorScheme.onSurface)
                  .withValues(alpha: 0.6),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: EdgeInsets.only(
        left: isMine ? 40 : 10,
        right: isMine ? 10 : 40,
        top: 6,
        bottom: 6,
      ),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: isMine
            ? [bubble]
            : [
                UserAvatar(photoUrl: senderPhotoUrl, radius: 15),
                const SizedBox(width: 8),
                Flexible(child: bubble),
              ],
      ),
    );
  }
}
