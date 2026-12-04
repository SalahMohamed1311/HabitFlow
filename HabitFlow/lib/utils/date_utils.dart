/// All habit dates are local calendar dates, never elapsed 24-hour durations.
/// This prevents daylight-saving changes from skipping or repeating dates.
abstract final class HabitDates {
  static DateTime day(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime addDays(DateTime value, int count) =>
      DateTime(value.year, value.month, value.day + count);

  static String key(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static DateTime parse(String value) {
    final parts = value.split('-');
    if (parts.length != 3) throw FormatException('Invalid date', value);
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final date = int.parse(parts[2]);
    final result = DateTime(year, month, date);
    if (key(result) != value) throw FormatException('Invalid date', value);
    return result;
  }

  static Iterable<DateTime> range(DateTime start, DateTime end) sync* {
    for (var date = day(start);
        !date.isAfter(day(end));
        date = addDays(date, 1)) {
      yield date;
    }
  }
}
