import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _period = 1;
  @override
  Widget build(BuildContext context) {
    final stats = context.watch<HabitProvider>().statistics;
    final today = HabitDates.day(DateTime.now());
    final start = switch (_period) {
      0 => today,
      1 => HabitDates.addDays(today, 1 - today.weekday),
      _ => DateTime(today.year, today.month),
    };
    final summary = stats.period(start, today, today: today);
    final primary = Theme.of(context).colorScheme.primary;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
      Text('Progress, not perfection.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('Every check-in is a vote for the person you want to become.'),
      const SizedBox(height: 24),
      SegmentedButton<int>(segments: const [
        ButtonSegment(value: 0, label: Text('Day')),
        ButtonSegment(value: 1, label: Text('Week')),
        ButtonSegment(value: 2, label: Text('Month')),
      ], selected: {_period}, onSelectionChanged: (value) => setState(() => _period = value.first)),
      const SizedBox(height: 20),
      LayoutBuilder(builder: (context, constraints) => Wrap(spacing: 12, runSpacing: 12, children: [
        for (final metric in [
          ('${summary.percentage}%', 'Completion rate'),
          ('${summary.completed}', 'Completed in period'),
          ('${stats.totalCompletions}', 'All-time completions'),
          ('${stats.bestStreak(today)}', 'Best scheduled-day streak'),
        ]) SizedBox(width: (constraints.maxWidth - 12) / 2,
          child: Metric(value: metric.$1, label: metric.$2)),
      ])),
      const SectionTitle('Your consistency'),
      Card(child: Padding(padding: const EdgeInsets.fromLTRB(12, 24, 20, 16),
        child: SizedBox(height: 250, child: BarChart(BarChartData(
          minY: 0, maxY: 100,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 25),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 38,
              interval: 25, getTitlesWidget: (value, meta) => Text('${value.toInt()}%', style: const TextStyle(fontSize: 10)))),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= summary.days.length) return const SizedBox.shrink();
                if (summary.days.length > 10 && index % 5 != 0 && index != summary.days.length - 1) {
                  return const SizedBox.shrink();
                }
                return Padding(padding: const EdgeInsets.only(top: 6), child: Text(
                  _period == 1 ? DateFormat('E').format(summary.days[index].date) : DateFormat('d').format(summary.days[index].date),
                  style: const TextStyle(fontSize: 10)));
              })),
          ),
          barGroups: [for (var index = 0; index < summary.days.length; index++)
            BarChartGroupData(x: index, barRods: [BarChartRodData(
              toY: summary.days[index].fraction * 100, color: primary,
              width: _period == 2 ? 7 : 18,
              borderRadius: BorderRadius.circular(5),
            )]),
          ],
        ))),
      )),
      const SizedBox(height: 12),
      Text('Percentages use actual scheduled opportunities through today. '
        'Week starts Monday. An empty period is 0%, not 100%. '
        'Past edits are not applied to earlier days.', style: Theme.of(context).textTheme.bodySmall),
      if (stats.totalCompletions == 0) const EmptyState(title: 'Your story starts here',
        message: 'Complete a habit to begin building your progress history.'),
    ]);
  }
}
