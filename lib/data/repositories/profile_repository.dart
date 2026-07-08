import '../../main.dart';

class ProfileRepository {
  ProfileRepository._();

  static Future<String> fetchFullName() async {
    final userId = supabase.auth.currentUser!.id;
    final row = await supabase
        .from('profiles')
        .select('full_name')
        .eq('id', userId)
        .single();
    return row['full_name'] as String;
  }
}
