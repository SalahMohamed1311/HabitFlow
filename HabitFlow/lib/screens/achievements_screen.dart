import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/common.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final achievements = context.watch<HabitProvider>().statistics.achievements(DateTime.now());
    return Scaffold(appBar: AppBar(title: const Text('Your milestones')),
      body: ContentWidth(child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('${achievements.where((a) => a.unlocked).length} milestones unlocked',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('Earned from your real check-ins. Correcting history recalculates badges.'),
        const SizedBox(height: 24),
        for (final achievement in achievements) Padding(padding: const EdgeInsets.only(bottom: 12),
          child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(children: [
            Icon(achievement.unlocked ? Icons.emoji_events_rounded : Icons.lock_outline,
              size: 38, color: achievement.unlocked ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline),
            const SizedBox(width: 18),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(achievement.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4), Text(achievement.description),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: achievement.fraction, minHeight: 6, borderRadius: BorderRadius.circular(6)),
              const SizedBox(height: 6),
              Text(achievement.unlocked ? 'Unlocked' : '${achievement.progress} / ${achievement.target}',
                style: Theme.of(context).textTheme.labelSmall),
            ])),
          ])))),
      ])));
  }
}
