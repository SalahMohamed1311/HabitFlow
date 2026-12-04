import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/models/category_model.dart';
import 'package:habitflow/models/habit_log_model.dart';
import 'package:habitflow/models/habit_model.dart';
import 'package:habitflow/models/quote_model.dart';
import 'package:habitflow/utils/date_utils.dart';

void main() {
  test('habit map round-trip includes archive, deletion and reminder', () {
    final habit = Habit(id: 4, title: 'Read', description: 'A chapter',
      categoryId: 2, frequency: HabitFrequency.weekdays,
      color: 0xFF167D6B, icon: 'book', reminderTime: '09:15',
      createdAt: DateTime(2026, 1, 1, 8), isArchived: true,
      deletedAt: DateTime(2026, 2, 1));
    final restored = Habit.fromMap(habit.toMap());
    expect(restored.toMap(), habit.toMap());
  });
  test('category and completion maps round-trip', () {
    const category = HabitCategory(id: 1, name: 'Health', color: 123, icon: 'spa');
    expect(HabitCategory.fromMap(category.toMap()).toMap(), category.toMap());
    final log = HabitLog(id: 3, habitId: 1, date: DateTime(2026, 1, 4),
      isDone: true, completedAt: DateTime(2026, 1, 4, 12));
    expect(HabitLog.fromMap(log.toMap()).toMap(), log.toMap());
  });
  test('quote accepts documented payload and rejects invalid JSON types', () {
    expect(Quote.fromJson({'id': 1, 'quote': ' Keep going ', 'author': ' A '}).text,
      'Keep going');
    for (final json in <Map<String, dynamic>>[
      {}, {'id': '1', 'quote': 'Hi', 'author': 'A'},
      {'id': 1, 'quote': '', 'author': 'A'},
      {'id': 1, 'quote': 'Hi', 'author': null},
    ]) {
      expect(() => Quote.fromJson(json), throwsFormatException);
    }
  });
  test('date keys reject overflow and add calendar days', () {
    expect(HabitDates.key(HabitDates.addDays(DateTime(2026, 1, 31), 1)), '2026-02-01');
    expect(() => HabitDates.parse('2026-02-30'), throwsFormatException);
  });
}
