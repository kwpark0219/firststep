import '../../main.dart';
import '../../models/message.dart';
import '../../models/teacher.dart';

class ConversationRepository {
  ConversationRepository._();

  static Future<List<Conversation>> fetchForCurrentUser() async {
    final userId = supabase.auth.currentUser!.id;
    final rows = await supabase
        .from('conversations')
        .select('*, messages(*)')
        .eq('parent_id', userId);
    final conversations = rows.map(Conversation.fromJson).toList()
      ..sort((a, b) {
        final aTime = a.messages.isEmpty
            ? DateTime.fromMillisecondsSinceEpoch(0)
            : a.messages.last.createdAt;
        final bTime = b.messages.isEmpty
            ? DateTime.fromMillisecondsSinceEpoch(0)
            : b.messages.last.createdAt;
        return bTime.compareTo(aTime);
      });
    return conversations;
  }

  /// Finds an existing conversation with this teacher, or starts a new one
  /// — backs Teacher Profile's "Chat" button. Matches by name since
  /// conversations aren't (yet) linked to teachers by id.
  static Future<Conversation> findOrCreateForTeacher(Teacher teacher) async {
    final userId = supabase.auth.currentUser!.id;
    final existing = await supabase
        .from('conversations')
        .select('*, messages(*)')
        .eq('parent_id', userId)
        .eq('other_party_name', teacher.name)
        .maybeSingle();
    if (existing != null) return Conversation.fromJson(existing);

    final inserted = await supabase
        .from('conversations')
        .insert({
          'parent_id': userId,
          'other_party_name': teacher.name,
          'other_party_initials': teacher.initials,
        })
        .select()
        .single();
    return Conversation.fromJson({...inserted, 'messages': const []});
  }

  static Future<void> markRead(String conversationId) async {
    await supabase
        .from('conversations')
        .update({'last_read_at': DateTime.now().toIso8601String()})
        .eq('id', conversationId);
  }

  static Future<ChatMessage> sendMessage(
    String conversationId,
    String text,
  ) async {
    final row = await supabase
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'is_me': true,
          'body': text,
        })
        .select()
        .single();
    return ChatMessage.fromJson(row);
  }
}
