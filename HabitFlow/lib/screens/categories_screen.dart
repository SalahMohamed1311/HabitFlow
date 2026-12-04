import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/habit_provider.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'add_edit_habit_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  int? _selected;

  Future<void> _edit([HabitCategory? category]) async {
    final provider = context.read<HabitProvider>();
    final result = await showDialog<HabitCategory>(context: context,
      builder: (_) => _CategoryDialog(category: category));
    if (result != null && mounted) {
      await guard(context, () => provider.saveCategory(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final habits = provider.activeHabits.where((habit) => _selected == null || habit.categoryId == _selected).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
      SectionTitle('Organize your growth', trailing: IconButton.filledTonal(
        tooltip: 'Create category', onPressed: provider.mutating ? null : _edit,
        icon: const Icon(Icons.add))),
      const Text('Tap a category to filter. Edit its name, icon, or color at any time.'),
      const SizedBox(height: 16),
      ChoiceChip(label: const Text('All active habits'), selected: _selected == null,
        onSelected: (_) => setState(() => _selected = null)),
      const SizedBox(height: 12),
      for (final category in provider.categories) Padding(
        padding: const EdgeInsets.only(bottom: 10), child: Card(child: ListTile(
          leading: Icon(AppTheme.icon(category.icon), color: Color(category.color)),
          title: Text(category.name),
          subtitle: Text('${provider.activeHabits.where((h) => h.categoryId == category.id).length} active habits'),
          selected: _selected == category.id,
          onTap: () => setState(() => _selected = category.id),
          trailing: PopupMenuButton<String>(onSelected: (action) async {
            if (action == 'edit') { await _edit(category); return; }
            final accepted = await confirm(context, 'Delete category?',
              'Only categories with no current or historical habit references can be deleted.');
            if (!context.mounted || !accepted) return;
            await guard(context, () async {
              try { await provider.deleteCategory(category.id!); }
              catch (_) { throw StateError('This category is still used by a habit or its history. Edit it instead.'); }
              if (mounted && _selected == category.id) setState(() => _selected = null);
            });
          }, itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete unused category')),
          ]),
        ))),
      const SectionTitle('Habits in this space'),
      if (habits.isEmpty) const EmptyState(title: 'Nothing here yet', message: 'Create a habit in this category.'),
      for (final habit in habits) ListTile(
        leading: Icon(AppTheme.icon(habit.icon), color: Color(habit.color)),
        title: Text(habit.title), subtitle: Text(habit.frequency.label),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push<void>(context,
          MaterialPageRoute(builder: (_) => AddEditHabitScreen(habit: habit)))),
    ]);
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.category});
  final HabitCategory? category;
  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late int _color;
  late String _icon;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name);
    _color = widget.category?.color ?? AppTheme.palette.first;
    _icon = widget.category?.icon ?? 'star';
  }
  @override
  void dispose() { _name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.category == null ? 'New category' : 'Edit category'),
    content: SizedBox(width: 360, child: SingleChildScrollView(child: Form(key: _form, child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: _name, validator: Validators.category, maxLength: 40,
          decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 16),
        Wrap(children: [for (final color in AppTheme.palette) IconButton(
          tooltip: 'Color ${AppTheme.palette.indexOf(color) + 1}',
          onPressed: () => setState(() => _color = color),
          icon: Icon(_color == color ? Icons.check_circle : Icons.circle, color: Color(color)))]),
        const SizedBox(height: 8),
        Wrap(children: [for (final entry in AppTheme.icons.entries) IconButton(
          tooltip: entry.key, isSelected: _icon == entry.key,
          onPressed: () => setState(() => _icon = entry.key), icon: Icon(entry.value))]),
      ],
    )))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () {
        if (!_form.currentState!.validate()) return;
        Navigator.pop(context, HabitCategory(id: widget.category?.id,
          name: _name.text.trim(), color: _color, icon: _icon));
      }, child: const Text('Save')),
    ],
  );
}
