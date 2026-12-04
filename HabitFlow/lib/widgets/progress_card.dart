import 'package:flutter/material.dart';
import '../services/statistics_engine.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.progress});
  final DayProgress progress;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(color: scheme.primaryContainer, child: Padding(
      padding: const EdgeInsets.all(24),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your daily rhythm', style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
          const SizedBox(height: 10),
          Text('${progress.completed} completed · ${progress.remaining} remaining',
            style: TextStyle(color: scheme.onPrimaryContainer)),
          const SizedBox(height: 8),
          Text(progress.total == 0 ? 'A fresh start awaits.' : 'One small step at a time.',
            style: TextStyle(color: scheme.onPrimaryContainer)),
        ])),
        const SizedBox(width: 12),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress.fraction),
          duration: const Duration(milliseconds: 650),
          builder: (context, value, child) => SizedBox(width: 76, height: 76,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.expand(child: CircularProgressIndicator(value: value, strokeWidth: 7,
                backgroundColor: scheme.onPrimaryContainer.withValues(alpha: .1))),
              Text('${(value * 100).round()}%', style: TextStyle(
                fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
            ])),
        ),
      ]),
    ));
  }
}
