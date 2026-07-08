import '../../main.dart';
import '../../models/teacher.dart';

class TeacherRepository {
  TeacherRepository._();

  static Future<List<Teacher>> fetchAll() async {
    final rows = await supabase
        .from('teachers')
        .select('*, reviews(*)')
        .order('rating', ascending: false)
        .order('created_at', referencedTable: 'reviews', ascending: false);
    return rows.map(Teacher.fromJson).toList();
  }
}
