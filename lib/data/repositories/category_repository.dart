import '../../main.dart';
import '../../models/category.dart';

class CategoryRepository {
  CategoryRepository._();

  static Future<List<Category>> fetchAll() async {
    final rows = await supabase
        .from('categories')
        .select()
        .order('sort_order', ascending: true);
    return rows.map(Category.fromJson).toList();
  }
}
