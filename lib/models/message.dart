class ChatMessage {
  const ChatMessage({required this.text, required this.isMe, required this.time});

  final String text;
  final bool isMe;
  final String time;
}

class Conversation {
  Conversation({
    required this.name,
    required this.initials,
    required this.timeLabel,
    required this.messages,
    this.unreadCount = 0,
  });

  final String name;
  final String initials;
  final String timeLabel;
  final List<ChatMessage> messages;
  int unreadCount;

  String get lastMessagePreview => messages.isEmpty ? '' : messages.last.text;
}
