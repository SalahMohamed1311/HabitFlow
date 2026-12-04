class HabitCategory {
  const HabitCategory({
    this.id,
    required this.name,
    required this.color,
    required this.icon,
  });

  final int? id;
  final String name;
  /// ARGB integer; independent of Flutter's UI classes.
  final int color;
  /// Stable application key, not a font code point.
  final String icon;

  factory HabitCategory.fromMap(Map<String, Object?> map) => HabitCategory(
        id: map['id'] as int,
        name: map['name'] as String,
        color: map['color'] as int,
        icon: map['icon'] as String,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name.trim(),
        'color': color,
        'icon': icon,
      };
}
