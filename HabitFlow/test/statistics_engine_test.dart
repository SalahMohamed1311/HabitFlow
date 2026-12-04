import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/models/habit_log_model.dart';
import 'package:habitflow/models/habit_model.dart';
import 'package:habitflow/services/statistics_engine.dart';

Habit habit({HabitFrequency frequency = HabitFrequency.daily}) => Habit(
  id: 1, title: 'Read', description: '', categoryId: 1,
  frequency: frequency, color: 1, icon: 'book', createdAt: DateTime(2026, 1, 1));
HabitRevision revision(DateTime date, {HabitFrequency frequency = HabitFrequency.daily,
  bool active = true}) => HabitRevision(habitId: 1, effectiveFrom: date,
    title: 'Read', categoryId: 1, frequency: frequency, color: 1,
    icon: 'book', isActive: active);
HabitLog done(int day) => HabitLog(habitId: 1, date: DateTime(2026, 1, day),
  isDone: true, completedAt: DateTime(2026, 1, day, 10));
StatisticsEngine engine(List<int> days, {List<HabitRevision>? revisions}) =>
  StatisticsEngine(habits: [habit()], logs: days.map(done).toList(),
    revisions: revisions ?? [revision(DateTime(2026, 1, 1))]);

void main() {
  test('zero opportunities has zero progress, never NaN', () {
    final stats = StatisticsEngine(habits: [], logs: [], revisions: []);
    expect(stats.daily(DateTime(2026, 1, 1), today: DateTime(2026, 1, 1)).fraction, 0);
  });
  test('daily and weighted period progress use stored logs', () {
    final stats = engine([1, 3]);
    final today = DateTime(2026, 1, 3);
    expect(stats.daily(today, today: today).percentage, 100);
    expect(stats.period(DateTime(2026, 1, 1), today, today: today).percentage, 67);
    expect(stats.period(DateTime(2026, 1, 1), DateTime(2026, 1, 9), today: today).total, 3);
    expect(stats.totalCompletions, 2);
  });
  test('best streak resets at a missed scheduled day', () {
    final stats = engine([1, 2, 4, 5, 6]);
    expect(stats.bestStreakFor(1, DateTime(2026, 1, 6)), 3);
  });
  test('pending today tolerates yesterday; missed yesterday breaks current streak', () {
    expect(engine([1, 2]).currentStreakFor(1, DateTime(2026, 1, 3)), 2);
    expect(engine([1, 2]).currentStreakFor(1, DateTime(2026, 1, 4)), 0);
  });
  test('weekdays skip weekends in streaks', () {
    // January 2 2026 is Friday; January 5 is Monday.
    final stats = engine([2, 5], revisions: [
      revision(DateTime(2026, 1, 2), frequency: HabitFrequency.weekdays),
    ]);
    expect(stats.bestStreakFor(1, DateTime(2026, 1, 5)), 2);
    expect(stats.currentStreakFor(1, DateTime(2026, 1, 5)), 2);
  });
  test('dated frequency revision does not rewrite earlier days', () {
    final stats = engine([2], revisions: [
      revision(DateTime(2026, 1, 1)),
      revision(DateTime(2026, 1, 3), frequency: HabitFrequency.weekdays),
    ]);
    final today = DateTime(2026, 1, 5);
    expect(stats.daily(DateTime(2026, 1, 1), today: today).total, 1);
    expect(stats.daily(DateTime(2026, 1, 3), today: today).total, 0);
  });
  test('deletion/archival preserves completions and breaks future streak', () {
    final stats = engine([1, 2], revisions: [
      revision(DateTime(2026, 1, 1)),
      revision(DateTime(2026, 1, 2), active: false),
    ]);
    final today = DateTime(2026, 1, 3);
    expect(stats.daily(DateTime(2026, 1, 2), today: today).completed, 1);
    expect(stats.daily(today, today: today).total, 0);
    expect(stats.currentStreakFor(1, today), 0);
    expect(stats.totalCompletions, 2);
  });
  test('milestones derive from data rather than demonstration values', () {
    final badges = engine([1, 2, 3]).achievements(DateTime(2026, 1, 3));
    expect(badges.firstWhere((a) => a.id == 'streak_3').unlocked, isTrue);
    expect(badges.firstWhere((a) => a.id == 'completion_10').unlocked, isFalse);
  });
}
