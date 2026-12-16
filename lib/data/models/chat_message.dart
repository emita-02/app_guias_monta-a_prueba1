class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.messageType,
    required this.content,
    required this.createdAt,
  });

  final int id;
  final String senderRole;
  final String messageType;
  final String content;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final senderRole = json['sender_role'];
    final messageType = json['message_type'];
    final content = json['content'];
    final createdAt = json['created_at'];
    if (id is! num ||
        senderRole is! String ||
        messageType is! String ||
        content is! String ||
        createdAt is! String) {
      throw const FormatException('Invalid chat message data.');
    }

    return ChatMessage(
      id: id.toInt(),
      senderRole: senderRole,
      messageType: messageType,
      content: content,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
