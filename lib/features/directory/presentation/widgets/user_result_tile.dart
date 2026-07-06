import 'package:chat_app/core/widgets/user_avatar.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:chat_app/features/chat/presentation/screens/message_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UserResultTile extends ConsumerWidget {
  final AppUser user;

  const UserResultTile({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: UserAvatar(
        photoUrl: user.photoUrl,
        radius: 25,
        badge: const OnlineBadge(),
      ),
      title: Text(user.name ?? user.email ?? 'Unknown'),
      subtitle: const Text(
        'Tap to start chatting',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () async {
        final roomId = await openRoomWith(ref, user.uid);
        if (!context.mounted) return;
        context.push(
          '/chat',
          extra: MessageScreenArgs(roomId: roomId, otherUser: user),
        );
      },
    );
  }
}
