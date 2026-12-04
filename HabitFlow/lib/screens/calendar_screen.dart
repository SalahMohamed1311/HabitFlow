import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/habit_provider.dart';
import '../services/statistics_engine.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/habit_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = HabitDates.day(DateTime.now());
  DateTime _focused = HabitDates.day(DateTime.now());
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final today = HabitDates.day(DateTime.now());
    final earliest = provider.habits.fold<DateTime>(today, (date, habit) =>
      habit.createdAt.isBefore(date) ? HabitDates.day(habit.createdAt) : date);
    final records = provider.records(_selected);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
      Text('Every day tells a story.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      Card(child: Padding(padding: const EdgeInsets.all(8), child: TableCalendar<HabitRecord>(
        firstDay: earliest, lastDay: today,
        focusedDay: _focused.isAfter(today) ? today : _focused,
        selectedDayPredicate: (day) => isSameDay(_selected, day),
        availableCalendarFormats: const {CalendarFormat.month: 'Month'},
        startingDayOfWeek: StartingDayOfWeek.monday,
        headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
        calendarStyle: CalendarStyle(
          selectedDecoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
          todayDecoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .3), shape: BoxShape.circle),
          markerDecoration: BoxDecoration(color: Theme.of(context).colorScheme.tertiary, shape: BoxShape.circle),
        ),
        eventLoader: (day) => provider.statistics.records(day, today: today).where((record) => record.isDone).toList(),
        onDaySelected: (selected, focused) => setState(() { _selected = selected; _focused = focused; }),
        onPageChanged: (focused) => _focused = focused,
      ))),
      const SizedBox(height: 8),
      const Text('Dots indicate completed habits. Future dates are unavailable.'),
      SectionTitle(DateFormat('EEEE, MMM d').format(_selected)),
      if (records.isEmpty) const EmptyState(title: 'No habits scheduled', message: 'There were no scheduled habits or completions on this date.'),
      for (final record in records) Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(left: 12, bottom: 6), child: Text(
          switch (record.status(today)) {
            HabitRecordStatus.completed => 'Completed',
            HabitRecordStatus.missed => 'Missed · tap to correct',
            HabitRecordStatus.pending => 'Not done yet',
          }, style: Theme.of(context).textTheme.labelMedium)),
        HabitCard(record: record,
          onToggle: provider.mutating ? null : () => guard(context,
            () => provider.setDone(record.habit.id!, _selected, !record.isDone))),
      ]),
    ]);
  }
}
