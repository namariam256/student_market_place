import 'json_utils.dart';

class ProductCategory {
  final int id;
  final String name;
  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromJson(Map<String, dynamic> j) => ProductCategory(
        id: asInt(j['category_id'] ?? j['id']),
        name: asNullableString(j['category_name'] ?? j['name']) ?? 'Other',
      );

  /// Decorative icon only; the category itself always comes from the backend.
  String get emoji => emojiFor(name);

  static String emojiFor(String? name) {
    final n = (name ?? '').toLowerCase();
    if (n.contains('electr')) return '💻';
    if (n.contains('book')) return '📚';
    if (n.contains('fashion') || n.contains('cloth')) return '👟';
    if (n.contains('home') || n.contains('living') || n.contains('furn')) {
      return '🏠';
    }
    if (n.contains('sport')) return '⚽';
    if (n.contains('service')) return '🧰';
    return '🎒';
  }
}
