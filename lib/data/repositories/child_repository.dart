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
}
