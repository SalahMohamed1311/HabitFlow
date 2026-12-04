import '../utils/date_utils.dart';

class HabitLog {
  const HabitLog({
    this.id,
    required this.habitId,
    required this.date,
    required this.isDone,
    this.completedAt,
  });

  final int? id;
  final int habitId;
  final DateTime date;
  final bool isDone;
  final DateTime? completedAt;

  factory HabitLog.fromMap(Map<String, Object?> map) => HabitLog(
        id: map['id'] as int,
        habitId: map['habit_id'] as int,
        date: HabitDates.parse(map['date'] as String),
        isDone: map['is_done'] == 1,
        completedAt: map['completed_at'] == null
            ? null
            : DateTime.parse(map['completed_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'habit_id': habitId,
        'date': HabitDates.key(date),
        'is_done': isDone ? 1 : 0,
        'completed_at': completedAt?.toIso8601String(),
      };
}
