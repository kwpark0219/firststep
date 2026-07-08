import '../../main.dart';
import '../../models/booking.dart';
import '../../models/teacher.dart';

class BookingRepository {
  BookingRepository._();

  static Future<List<Booking>> fetchForCurrentUser() async {
    final userId = supabase.auth.currentUser!.id;
    final rows = await supabase
        .from('bookings')
        .select('*, teachers(*)')
        .eq('parent_id', userId)
        .order('class_date', ascending: true);
    return rows.map(Booking.fromJson).toList();
  }

  static Future<void> create({
    required Teacher teacher,
    required DateTime date,
    required String time,
  }) async {
    final userId = supabase.auth.currentUser!.id;
    final dateOnly = date.toIso8601String().split('T').first;
    await supabase.from('bookings').insert({
      'parent_id': userId,
      'teacher_id': teacher.id,
      'class_date': dateOnly,
      'class_time': time,
      'status': 'pending',
    });
  }
}
