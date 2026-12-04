import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/common.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/quote_card.dart';
import 'add_edit_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _search = '';
  int? _category;
  CompletionFilter _completion = CompletionFilter.all;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final today = DateTime.now();
    final hour = today.hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';
    final records = provider.records(today, search: _search,
        categoryId: _category, completion: _completion);
    return RefreshIndicator(
      onRefresh: () async { await provider.reload(); await provider.refreshQuote(force: true); },
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Text(DateFormat('EEEE, MMMM d').format(today).toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          Text('$greeting.\nMake room for growth.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.2)),
          const SizedBox(height: 24),
          ProgressCard(progress: provider.statistics.daily(today, today: today)),
          const SizedBox(height: 16),
          QuoteCard(result: provider.quote, loading: provider.quoteLoading,
              onRefresh: () => provider.refreshQuote(force: true)),
          if (provider.reminderWarning != null) Padding(padding: const EdgeInsets.only(top: 16),
            child: Text(provider.reminderWarning!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          SectionTitle('Today’s habits', trailing: IconButton.filledTonal(
            tooltip: 'Add habit', onPressed: () => Navigator.push<void>(context,
              MaterialPageRoute(builder: (_) => const AddEditHabitScreen())),
            icon: const Icon(Icons.add))),
          TextField(onChanged: (value) => setState(() => _search = value),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Find your habit')),
          const SizedBox(height: 12),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: const Text('All categories'),
              selected: _category == null, onSelected: (_) => setState(() => _category = null))),
            for (final category in provider.categories)
              Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(category.name),
                selected: _category == category.id, onSelected: (_) => setState(() => _category = category.id))),
          ])),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [for (final filter in CompletionFilter.values)
            FilterChip(label: Text(switch (filter) {
              CompletionFilter.all => 'All', CompletionFilter.done => 'Done', CompletionFilter.notDone => 'Not done',
            }), selected: _completion == filter,
              onSelected: (_) => setState(() => _completion = filter)),
          ]),
          const SizedBox(height: 16),
          if (records.isEmpty) const EmptyState(title: 'Space for a fresh start',
            message: 'Add a habit or adjust your filters. Only habits scheduled today appear here.'),
          for (final record in records) HabitCard(record: record,
            streak: provider.statistics.currentStreakFor(record.habit.id!, today),
            onToggle: provider.mutating ? null : () => guard(context,
              () => provider.setDone(record.habit.id!, today, !record.isDone)),
            onEdit: record.habit.deletedAt != null ? null : () => Navigator.push<void>(context,
              MaterialPageRoute(builder: (_) => AddEditHabitScreen(habit: record.habit)))),
        ],
      ),
    );
  }
}
