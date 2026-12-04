import 'package:flutter/material.dart';
import '../services/statistics_engine.dart';
import '../utils/app_theme.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.record, this.onToggle, this.onEdit, this.streak});
  final HabitRecord record;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final int? streak;

  @override
  Widget build(BuildContext context) {
    final color = Color(record.revision.color);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      margin: const EdgeInsets.only(bottom: 12),
      child: Card(child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(width: 46, height: 46,
            decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)),
            child: Icon(AppTheme.icon(record.revision.icon), color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(record.revision.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(
              decoration: record.isDone ? TextDecoration.lineThrough : null,
            )),
            const SizedBox(height: 4),
            Text('${record.revision.frequency.label}'
                '${streak == null || streak == 0 ? '' : ' · $streak-day streak'}',
                style: Theme.of(context).textTheme.bodySmall),
          ])),
          if (onEdit != null) IconButton(tooltip: 'Edit habit', onPressed: onEdit, icon: const Icon(Icons.more_horiz)),
          Semantics(label: 'Mark ${record.revision.title} ${record.isDone ? 'not done' : 'done'}',
            child: Checkbox(value: record.isDone, onChanged: onToggle == null ? null : (_) => onToggle!()),
          ),
        ]),
      )),
    );
  }
}
