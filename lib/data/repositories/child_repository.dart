import '../../main.dart';
import '../../models/child.dart';

class ChildRepository {
  ChildRepository._();

  static Future<List<Child>> fetchForCurrentUser() async {
    final userId = supabase.auth.currentUser!.id;
    final rows = await supabase
        .from('children')
        .select('*, child_classes(*)')
        .eq('parent_id', userId)
        .order('created_at', ascending: true);
    return rows.map(Child.fromJson).toList();
  }

  static String _initialsFor(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w[0].toUpperCase());
    return letters.join();
  }

  static Future<void> create({
    required String name,
    required int birthYear,
    required List<String> traits,
    required List<String> interests,
  }) async {
    final userId = supabase.auth.currentUser!.id;
    await supabase.from('children').insert({
      'parent_id': userId,
      'name': name,
      'initials': _initialsFor(name),
      'birth_year': birthYear,
      'traits': traits,
      'interests': interests,
    });
  }

  static Future<void> update({
    required String id,
    required String name,
    required int birthYear,
    required List<String> traits,
    required List<String> interests,
  }) async {
    await supabase
        .from('children')
        .update({
          'name': name,
          'initials': _initialsFor(name),
          'birth_year': birthYear,
          'traits': traits,
          'interests': interests,
        })
        .eq('id', id);
  }

  static Future<void> delete(String id) async {
    await supabase.from('children').delete().eq('id', id);
  }
}
