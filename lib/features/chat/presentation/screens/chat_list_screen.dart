import 'package:chat_app/core/widgets/loading_indicator.dart';
import 'package:chat_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:chat_app/features/chat/presentation/screens/message_screen.dart';
import 'package:chat_app/features/chat/presentation/widgets/chat_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(chatRoomsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () => context.push('/search'),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Icon(Icons.search, color: colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Text(
                    'Search people',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: roomsAsync.when(
            loading: () => const LoadingIndicator(),
            error: (error, _) =>
                Center(child: Text('Something went wrong: $error')),
            data: (rooms) {
              if (rooms.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      const Text('No conversations yet'),
                      const SizedBox(height: 4),
                      Text(
                        'Search for people to start chatting',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                itemCount: rooms.length,
                itemBuilder: (context, index) {
                  final room = rooms[index];
                  return ChatListTile(
                    room: room,
                    onTap: () => context.push(
                      '/chat',
                      extra: MessageScreenArgs(
                        roomId: room.id,
                        otherUser: room.otherUser,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
