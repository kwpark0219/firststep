import '../utils/date_labels.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      text: json['body'] as String,
      isMe: json['is_me'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String text;
  final bool isMe;
  final DateTime createdAt;

  String get time => formatMessageTime(createdAt);
}

class Conversation {
  Conversation({
    required this.id,
    required this.name,
    required this.initials,
    required this.messages,
    this.lastReadAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final messagesJson = json['messages'] as List<dynamic>? ?? const [];
    final messages =
        messagesJson
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return Conversation(
      id: json['id'] as String,
      name: json['other_party_name'] as String,
      initials: json['other_party_initials'] as String,
      messages: messages,
      lastReadAt: json['last_read_at'] != null
          ? DateTime.parse(json['last_read_at'] as String)
          : null,
    );
  }

  final String id;
  final String name;
  final String initials;
  final List<ChatMessage> messages;
  DateTime? lastReadAt;

  String get lastMessagePreview => messages.isEmpty ? '' : messages.last.text;

  String get timeLabel => messages.isEmpty ? '' : messages.last.time;

  int get unreadCount {
    final readAt = lastReadAt;
    return messages
        .where((m) => !m.isMe && (readAt == null || m.createdAt.isAfter(readAt)))
        .length;
  }
}
