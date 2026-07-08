import 'package:flutter/material.dart';

const _iconsByName = {
  'pool': Icons.pool_rounded,
  'menu_book': Icons.menu_book_rounded,
  'palette': Icons.palette_rounded,
  'music_note': Icons.music_note_rounded,
  'sports_gymnastics': Icons.sports_gymnastics_rounded,
  'sports_soccer': Icons.sports_soccer_rounded,
  'extension': Icons.extension_rounded,
  'fitness_center': Icons.fitness_center_rounded,
  'psychology': Icons.psychology_rounded,
  'favorite': Icons.favorite_rounded,
};

/// Maps a DB `icon_name` (categories.icon_name, children.interests) to the
/// Material icon it stands for.
IconData iconForName(String name) => _iconsByName[name] ?? Icons.circle_outlined;

/// (label, icon_name) pairs offered when picking a child's interests —
/// icon_name values must match `_iconsByName` above and `categories.icon_name`.
const interestOptions = [
  ('Swimming', 'pool'),
  ('English', 'menu_book'),
  ('Art', 'palette'),
  ('Music', 'music_note'),
  ('Ballet', 'sports_gymnastics'),
  ('Sports', 'sports_soccer'),
  ('Montessori', 'extension'),
  ('Gym', 'fitness_center'),
  ('Development', 'psychology'),
  ('Therapy', 'favorite'),
];

class Category {
  const Category({required this.id, required this.name, required this.icon});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: iconForName(json['icon_name'] as String),
    );
  }

  final String id;
  final String name;
  final IconData icon;
}
