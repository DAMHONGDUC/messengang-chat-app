class ChatMessageType {
  ChatMessageType._();

  static const text = 'text';
  static const image = 'image';
}

class ChatMessage {
  final String roomId;
  final String fromUserId;
  final String text;
  final String type;
  final DateTime sentAt;

  const ChatMessage({
    required this.roomId,
    required this.fromUserId,
    required this.text,
    required this.sentAt,
    this.type = ChatMessageType.text,
  });
}
