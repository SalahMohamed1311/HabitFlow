import '../models/achievement_model.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import '../utils/date_utils.dart';

enum HabitRecordStatus { completed, missed, pending }

class HabitRecord {
  const HabitRecord({
    required this.habit,
    required this.revision,
    required this.date,
    required this.isDone,
    required this.scheduled,
  });
  final Habit habit;
  final HabitRevision revision;
  final DateTime date;
  final bool isDone;
  final bool scheduled;

  HabitRecordStatus status(DateTime today) => isDone
      ? HabitRecordStatus.completed
      : date.isBefore(HabitDates.day(today))
          ? HabitRecordStatus.missed
          : HabitRecordStatus.pending;
}

class DayProgress {
  const DayProgress(this.date, this.total, this.completed);
  final DateTime date;
  final int total;
  final int completed;
  int get remaining => total - completed;
  double get fraction => total == 0 ? 0 : completed / total;
  int get percentage => (fraction * 100).round();
}

class PeriodProgress {
  const PeriodProgress(this.days);
  final List<DayProgress> days;
  int get total => days.fold(0, (sum, day) => sum + day.total);
  int get completed => days.fold(0, (sum, day) => sum + day.completed);
  double get fraction => total == 0 ? 0 : completed / total;
  int get percentage => (fraction * 100).round();
}

/// Pure Dart computations: no widget, database, clock, or platform dependency.
/// Callers inject today's date so calculations and tests are deterministic.
class StatisticsEngine {
  StatisticsEngine({
    required List<Habit> habits,
    required List<HabitLog> logs,
    required List<HabitRevision> revisions,
  })  : habits = List.unmodifiable(habits),
        _logs = {
          for (final log in logs) '${log.habitId}/${HabitDates.key(log.date)}': log,
        } {
    for (final revision in revisions) {
      (_revisions[revision.habitId] ??= []).add(revision);
    }
    for (final list in _revisions.values) {
      list.sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    }
  }

  final List<Habit> habits;
  final Map<String, HabitLog> _logs;
  final Map<int, List<HabitRevision>> _revisions = {};

  HabitRevision? revisionAt(int id, DateTime date) {
    final day = HabitDates.day(date);
    final revisions = _revisions[id] ?? const <HabitRevision>[];
    for (final revision in revisions.reversed) {
      if (!revision.effectiveFrom.isAfter(day)) return revision;
    }
    return null;
  }

  bool isDone(int id, DateTime date) =>
      _logs['$id/${HabitDates.key(date)}']?.isDone ?? false;

  List<HabitRecord> records(DateTime date, {required DateTime today}) {
    final day = HabitDates.day(date);
    if (day.isAfter(HabitDates.day(today))) return [];
    final result = <HabitRecord>[];
    for (final habit in habits) {
      final revision = revisionAt(habit.id!, day);
      if (revision == null) continue;
      final scheduled = revision.isActive && revision.frequency.includes(day);
      final done = isDone(habit.id!, day);
      // A same-day edit/deletion must never hide an existing completion.
      if (scheduled || done) {
        result.add(HabitRecord(
          habit: habit, revision: revision, date: day,
          isDone: done, scheduled: scheduled,
        ));
      }
    }
    return result;
  }

  DayProgress daily(DateTime date, {required DateTime today}) {
    final entries = records(date, today: today);
    return DayProgress(HabitDates.day(date), entries.length,
        entries.where((record) => record.isDone).length);
  }

  PeriodProgress period(DateTime start, DateTime end, {required DateTime today}) =>
      PeriodProgress([
        for (final day in HabitDates.range(start, end))
          if (!day.isAfter(HabitDates.day(today))) daily(day, today: today),
      ]);

  /// Week-to-date uses a Monday start. Future dates never enter denominators.
  PeriodProgress week(DateTime today) {
    final start = HabitDates.addDays(today, 1 - today.weekday);
    return period(start, today, today: today);
  }

  PeriodProgress month(DateTime today) =>
      period(DateTime(today.year, today.month), today, today: today);

  int get totalCompletions => _logs.values.where((log) => log.isDone).length;

  int bestStreakFor(int habitId, DateTime today) {
    final revisions = _revisions[habitId];
    if (revisions == null || revisions.isEmpty) return 0;
    var best = 0;
    var streak = 0;
    for (final day in HabitDates.range(revisions.first.effectiveFrom, today)) {
      final revision = revisionAt(habitId, day)!;
      if (!revision.isActive) {
        // Archived periods break a streak; ordinary unscheduled days do not.
        if (isDone(habitId, day)) {
          streak++;
          if (streak > best) best = streak;
        }
        streak = 0;
        continue;
      }
      if (!revision.frequency.includes(day) && !isDone(habitId, day)) continue;
      streak = isDone(habitId, day) ? streak + 1 : 0;
      if (streak > best) best = streak;
    }
    return best;
  }

  int currentStreakFor(int habitId, DateTime today) {
    final revisions = _revisions[habitId];
    if (revisions == null || revisions.isEmpty) return 0;
    var streak = 0;
    for (var day = HabitDates.day(today);
        !day.isBefore(revisions.first.effectiveFrom);
        day = HabitDates.addDays(day, -1)) {
      final revision = revisionAt(habitId, day)!;
      if (!revision.isActive) break;
      if (!revision.frequency.includes(day) && !isDone(habitId, day)) continue;
      if (isDone(habitId, day)) {
        streak++;
      } else if (day != HabitDates.day(today)) {
        break;
      }
      // An unfinished scheduled day today does not break yesterday's streak.
    }
    return streak;
  }

  int bestStreak(DateTime today) => habits.fold(0, (best, habit) {
        final candidate = bestStreakFor(habit.id!, today);
        return candidate > best ? candidate : best;
      });

  List<Achievement> achievements(DateTime today) => Achievement.evaluate(
        completions: totalCompletions,
        bestStreak: bestStreak(today),
      );
}
