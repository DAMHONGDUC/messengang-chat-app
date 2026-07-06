import 'package:chat_app/core/widgets/loading_indicator.dart';
import 'package:chat_app/core/widgets/user_avatar.dart';
import 'package:chat_app/features/auth/domain/entities/app_user.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:chat_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:chat_app/features/chat/presentation/widgets/chat_input_field.dart';
import 'package:chat_app/features/chat/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MessageScreenArgs {
  final String roomId;
  final AppUser otherUser;

  const MessageScreenArgs({required this.roomId, required this.otherUser});
}

class MessageScreen extends ConsumerStatefulWidget {
  final MessageScreenArgs args;

  const MessageScreen({super.key, required this.args});

  @override
  ConsumerState<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends ConsumerState<MessageScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  bool _hasText = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _handleSend(String currentUserId) async {
    if (!_hasText) {
      Fluttertoast.showToast(msg: 'Nothing to send');
      return;
    }
    final text = _inputController.text.trim();
    _inputController.clear();
    setState(() => _hasText = false);

    final message = ChatMessage(
      roomId: widget.args.roomId,
      fromUserId: currentUserId,
      text: text,
      sentAt: DateTime.now(),
    );
    final ok = await ref
        .read(sendMessageControllerProvider.notifier)
        .send(message);
    if (ok) _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).value;
    final messagesAsync = ref.watch(messagesProvider(widget.args.roomId));
    final otherUser = widget.args.otherUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(photoUrl: otherUser.photoUrl, radius: 20),
            const SizedBox(width: 10),
            Text(otherUser.name ?? otherUser.email ?? 'Unknown'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messagesAsync.when(
                loading: () => const LoadingIndicator(),
                error: (error, _) =>
                    Center(child: Text('Failed to load messages: $error')),
                data: (messages) {
                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          UserAvatar(photoUrl: otherUser.photoUrl, radius: 50),
                          const SizedBox(height: 10),
                          Text(
                            otherUser.name ?? otherUser.email ?? 'Unknown',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          const Text('Say hello...'),
                        ],
                      ),
                    );
                  }
                  _scrollToEnd();
                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMine = message.fromUserId == currentUser?.uid;
                      return MessageBubble(
                        message: message,
                        isMine: isMine,
                        senderPhotoUrl: isMine ? null : otherUser.photoUrl,
                      );
                    },
                  );
                },
              ),
            ),
            ChatInputField(
              controller: _inputController,
              hasText: _hasText,
              onChanged: (text) => setState(() => _hasText = text.isNotEmpty),
              onSend: () {
                final uid = currentUser?.uid;
                if (uid != null) _handleSend(uid);
              },
            ),
          ],
        ),
      ),
    );
  }
}
