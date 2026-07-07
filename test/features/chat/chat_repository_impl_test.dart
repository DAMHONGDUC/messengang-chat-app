import 'package:chat_app/features/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:chat_app/features/chat/domain/entities/chat_message.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatRepositoryImpl', () {
    late FakeFirebaseFirestore firestore;
    late ChatRepositoryImpl repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = ChatRepositoryImpl(
        chatDataSource: ChatRemoteDataSourceImpl(firestore: firestore),
        profileDataSource: UserProfileRemoteDataSourceImpl(
          firestore: firestore,
        ),
      );
    });

    test('computeRoomId is deterministic regardless of argument order', () {
      final a = repository.computeRoomId('user-a', 'user-b');
      final b = repository.computeRoomId('user-b', 'user-a');
      expect(a, equals(b));
    });

    test('ensureRoomExists is idempotent and stores participant ids', () async {
      final roomId = repository.computeRoomId('user-a', 'user-b');

      await repository.ensureRoomExists(roomId, ['user-a', 'user-b']);
      await repository.ensureRoomExists(roomId, ['user-a', 'user-b']);

      final rooms = await firestore.collection('room').get();
      expect(rooms.docs, hasLength(1));
      expect(rooms.docs.first.id, roomId);
    });

    test(
      'sendMessage stores the message and updates the room preview',
      () async {
        final roomId = repository.computeRoomId('user-a', 'user-b');
        await repository.ensureRoomExists(roomId, ['user-a', 'user-b']);

        await repository.sendMessage(
          ChatMessage(
            roomId: roomId,
            fromUserId: 'user-a',
            text: 'hello there',
            sentAt: DateTime(2024, 1, 1, 12),
          ),
        );

        final messages = await repository.watchMessages(roomId).first;
        expect(messages, hasLength(1));
        expect(messages.single.text, 'hello there');

        final roomDoc = await firestore.collection('room').doc(roomId).get();
        expect(roomDoc.data()!['lastMessage'], 'hello there');
      },
    );

    test('watchMessages orders messages chronologically', () async {
      final roomId = repository.computeRoomId('user-a', 'user-b');
      await repository.ensureRoomExists(roomId, ['user-a', 'user-b']);

      await repository.sendMessage(
        ChatMessage(
          roomId: roomId,
          fromUserId: 'user-a',
          text: 'first',
          sentAt: DateTime(2024, 1, 1, 12, 0, 0),
        ),
      );
      await repository.sendMessage(
        ChatMessage(
          roomId: roomId,
          fromUserId: 'user-b',
          text: 'second',
          sentAt: DateTime(2024, 1, 1, 12, 0, 1),
        ),
      );

      final messages = await repository.watchMessages(roomId).first;
      expect(messages.map((m) => m.text).toList(), ['first', 'second']);
    });
  });
}
