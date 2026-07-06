import 'dart:async';

import 'package:chat_app/core/providers/firebase_providers.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:chat_app/features/chat/domain/entities/chat_room.dart';
import 'package:chat_app/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl(firestore: ref.watch(firestoreProvider));
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    chatDataSource: ref.watch(chatRemoteDataSourceProvider),
    profileDataSource: ref.watch(userProfileRemoteDataSourceProvider),
  );
});

/// The current user's chat rooms, newest activity first.
final chatRoomsProvider = StreamProvider<List<ChatRoom>>((ref) {
  final currentUser = ref.watch(currentUserProvider).value;
  if (currentUser == null) return Stream.value(const []);
  return ref.watch(chatRepositoryProvider).watchRoomsForUser(currentUser.uid);
});

final messagesProvider = StreamProvider.family<List<ChatMessage>, String>((
  ref,
  roomId,
) {
  return ref.watch(chatRepositoryProvider).watchMessages(roomId);
});

/// Ensures a 1:1 room exists between the current user and [otherUserId] and
/// returns its room id.
Future<String> openRoomWith(WidgetRef ref, String otherUserId) async {
  final currentUser = ref.read(currentUserProvider).value;
  if (currentUser == null) {
    throw StateError('Cannot open a chat room while signed out.');
  }
  final repository = ref.read(chatRepositoryProvider);
  final roomId = repository.computeRoomId(currentUser.uid, otherUserId);
  await repository.ensureRoomExists(roomId, [currentUser.uid, otherUserId]);
  return roomId;
}

final sendMessageControllerProvider =
    AsyncNotifierProvider.autoDispose<SendMessageController, void>(
      SendMessageController.new,
    );

class SendMessageController extends AsyncNotifier<void> {
  late final ChatRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(chatRepositoryProvider);
  }

  Future<bool> send(ChatMessage message) async {
    state = const AsyncLoading();
    try {
      await _repository.sendMessage(message);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
