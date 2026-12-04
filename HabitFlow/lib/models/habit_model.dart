import '../utils/date_utils.dart';

enum HabitFrequency {
  daily('Every day'),
  weekdays('Weekdays'),
  weekends('Weekends');

  const HabitFrequency(this.label);
  final String label;

  bool includes(DateTime date) => switch (this) {
        daily => true,
        weekdays => date.weekday <= DateTime.friday,
        weekends => date.weekday >= DateTime.saturday,
      };

  static HabitFrequency decode(String value) => values.firstWhere(
        (item) => item.name == value,
        orElse: () => throw FormatException('Unknown frequency: $value'),
      );
}

class Habit {
  const Habit({
    this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.frequency,
    required this.color,
    required this.icon,
    this.reminderTime,
    required this.createdAt,
    this.isArchived = false,
    this.deletedAt,
  });

  final int? id;
  final String title;
  final String description;
  final int categoryId;
  final HabitFrequency frequency;
  final int color;
  final String icon;
  /// Local wall time as HH:mm. Null means no reminder.
  final String? reminderTime;
  final DateTime createdAt;
  final bool isArchived;
  final DateTime? deletedAt;

  factory Habit.fromMap(Map<String, Object?> map) => Habit(
        id: map['id'] as int,
        title: map['title'] as String,
        description: map['description'] as String,
        categoryId: map['category_id'] as int,
        frequency: HabitFrequency.decode(map['frequency'] as String),
        color: map['color'] as int,
        icon: map['icon'] as String,
        reminderTime: map['reminder_time'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        isArchived: map['is_archived'] == 1,
        deletedAt: map['deleted_at'] == null
            ? null
            : DateTime.parse(map['deleted_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title.trim(),
        'description': description.trim(),
        'category_id': categoryId,
        'frequency': frequency.name,
        'color': color,
        'icon': icon,
        'reminder_time': reminderTime,
        'created_at': createdAt.toIso8601String(),
        'is_archived': isArchived ? 1 : 0,
        'deleted_at': deletedAt?.toIso8601String(),
      };
}

/// An effective-dated snapshot. A later edit replaces only the future schedule,
/// rather than applying today's frequency retroactively to older statistics.
class HabitRevision {
  const HabitRevision({
    required this.habitId,
    required this.effectiveFrom,
    required this.title,
    required this.categoryId,
    required this.frequency,
    required this.color,
    required this.icon,
    required this.isActive,
  });

  final int habitId;
  final DateTime effectiveFrom;
  final String title;
  final int categoryId;
  final HabitFrequency frequency;
  final int color;
  final String icon;
  final bool isActive;

  factory HabitRevision.fromMap(Map<String, Object?> map) => HabitRevision(
        habitId: map['habit_id'] as int,
        effectiveFrom: HabitDates.parse(map['effective_from'] as String),
        title: map['title'] as String,
        categoryId: map['category_id'] as int,
        frequency: HabitFrequency.decode(map['frequency'] as String),
        color: map['color'] as int,
        icon: map['icon'] as String,
        isActive: map['is_active'] == 1,
      );

  static Map<String, Object?> snapshot(Habit habit, DateTime effectiveFrom) => {
        'habit_id': habit.id!,
        'effective_from': HabitDates.key(effectiveFrom),
        'title': habit.title.trim(),
        'category_id': habit.categoryId,
        'frequency': habit.frequency.name,
        'color': habit.color,
        'icon': habit.icon,
        'is_active': !habit.isArchived && habit.deletedAt == null ? 1 : 0,
      };
}
