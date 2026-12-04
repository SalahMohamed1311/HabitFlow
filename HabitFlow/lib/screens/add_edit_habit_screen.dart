import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

class AddEditHabitScreen extends StatefulWidget {
  const AddEditHabitScreen({super.key, this.habit});
  final Habit? habit;
  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late HabitFrequency _frequency;
  int? _category;
  late int _color;
  late String _icon;
  TimeOfDay? _reminder;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _title = TextEditingController(text: habit?.title);
    _description = TextEditingController(text: habit?.description);
    _frequency = habit?.frequency ?? HabitFrequency.daily;
    _category = habit?.categoryId;
    _color = habit?.color ?? AppTheme.palette.first;
    _icon = habit?.icon ?? 'spa';
    if (habit?.reminderTime != null) {
      final parts = habit!.reminderTime!.split(':');
      _reminder = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
  }

  @override
  void dispose() { _title.dispose(); _description.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    await guard(context, () async {
      final reminder = _reminder;
      await context.read<HabitProvider>().saveHabit(Habit(
        id: widget.habit?.id, title: _title.text, description: _description.text,
        categoryId: _category!, frequency: _frequency, color: _color, icon: _icon,
        reminderTime: reminder == null ? null :
            '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}',
        createdAt: widget.habit?.createdAt ?? DateTime.now(),
        isArchived: widget.habit?.isArchived ?? false,
      ));
      if (mounted) Navigator.pop(context);
    });
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.habit == null ? 'Create a habit' : 'Refine your habit')),
      body: ContentWidth(child: Form(key: _form, child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text('Small actions. Lasting change.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Make it specific, achievable, and yours.'),
          const SizedBox(height: 24),
          TextFormField(controller: _title, validator: Validators.title, maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Habit name', hintText: 'Read for 15 minutes')),
          const SizedBox(height: 16),
          TextFormField(controller: _description, validator: Validators.description,
            maxLength: 1000, minLines: 2, maxLines: 4,
            decoration: const InputDecoration(labelText: 'Why does this matter? (optional)')),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [for (final category in provider.categories)
              DropdownMenuItem(value: category.id, child: Text(category.name))],
            onChanged: (value) => setState(() => _category = value),
            validator: (value) => value == null ? 'Choose a category.' : null),
          const SizedBox(height: 16),
          DropdownButtonFormField<HabitFrequency>(initialValue: _frequency,
            decoration: const InputDecoration(labelText: 'Repeat'),
            items: [for (final frequency in HabitFrequency.values)
              DropdownMenuItem(value: frequency, child: Text(frequency.label))],
            onChanged: (value) { if (value != null) setState(() => _frequency = value); }),
          const SectionTitle('Make it yours'),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final color in AppTheme.palette)
            Semantics(label: 'Color ${AppTheme.palette.indexOf(color) + 1}', selected: _color == color,
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(backgroundColor: Color(color).withValues(alpha: .2)),
                onPressed: () => setState(() => _color = color),
                icon: Icon(_color == color ? Icons.check_circle : Icons.circle, color: Color(color)))),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final entry in AppTheme.icons.entries)
            IconButton(tooltip: entry.key, isSelected: _icon == entry.key,
              selectedIcon: Icon(entry.value, color: Theme.of(context).colorScheme.primary),
              onPressed: () => setState(() => _icon = entry.key), icon: Icon(entry.value)),
          ]),
          const SectionTitle('A gentle nudge'),
          SwitchListTile(contentPadding: EdgeInsets.zero,
            title: const Text('Habit reminder'),
            subtitle: const Text('Also enable notifications in Settings. Local device time.'),
            value: _reminder != null,
            onChanged: (enabled) async {
              if (!enabled) { setState(() => _reminder = null); return; }
              final value = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
              if (mounted && value != null) setState(() => _reminder = value);
            }),
          if (_reminder != null) ListTile(contentPadding: EdgeInsets.zero,
            title: Text(_reminder!.format(context)), trailing: const Icon(Icons.schedule),
            onTap: () async {
              final value = await showTimePicker(context: context, initialTime: _reminder!);
              if (mounted && value != null) setState(() => _reminder = value);
            }),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _saving || provider.mutating ? null : _save,
            icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
            label: Text(_saving ? 'Saving…' : 'Save habit')),
          if (widget.habit != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: _saving || provider.mutating ? null : () => guard(context, () async {
              await provider.archiveHabit(widget.habit!.id!, !widget.habit!.isArchived);
              if (context.mounted) Navigator.pop(context);
            }), icon: const Icon(Icons.archive_outlined),
              label: Text(widget.habit!.isArchived ? 'Restore habit' : 'Archive habit')),
            TextButton.icon(onPressed: _saving || provider.mutating ? null : () async {
              final accepted = await confirm(context, 'Delete habit?',
                'This removes the habit from your active list. Past completions and history are retained.');
              if (!context.mounted || !accepted) return;
              await guard(context, () async {
                await provider.deleteHabit(widget.habit!.id!);
                if (context.mounted) Navigator.pop(context);
              });
            }, icon: const Icon(Icons.delete_outline), label: const Text('Delete habit')),
          ],
        ],
      ))),
    );
  }
}
