import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/common.dart';
import 'achievements_screen.dart';
import 'add_edit_habit_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = context.watch<ThemeProvider>();
    final habits = context.watch<HabitProvider>();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 40), children: [
      Text('Designed around you.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SectionTitle('Appearance'),
      SegmentedButton<ThemeMode>(segments: const [
        ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.auto_mode), label: Text('Auto')),
        ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
        ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
      ], selected: {theme.mode}, onSelectionChanged: (value) => guard(context, () => theme.setMode(value.first))),
      const SectionTitle('Gentle reminders'),
      Card(child: SwitchListTile(title: const Text('Enable notifications'),
        subtitle: const Text('Reminders use local time and may be delayed by your device. Up to 60 weekday requests.'),
        value: settings.notificationsEnabled,
        onChanged: (enabled) => guard(context, () async {
          await settings.setNotificationsEnabled(enabled);
          await habits.syncReminders();
        }))),
      if (habits.reminderWarning != null) Padding(padding: const EdgeInsets.all(12), child: Text(habits.reminderWarning!)),
      TextButton.icon(onPressed: () => habits.syncReminders(),
        icon: const Icon(Icons.sync), label: const Text('Reschedule reminders')),
      const SectionTitle('Your journey'),
      Card(child: Column(children: [
        ListTile(leading: const Icon(Icons.emoji_events_outlined), title: const Text('Achievements'),
          trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push<void>(context,
            MaterialPageRoute(builder: (_) => const AchievementsScreen()))),
        ListTile(leading: const Icon(Icons.replay), title: const Text('Replay introduction'),
          onTap: () => guard(context, () async {
            if (await confirm(context, 'Replay introduction?', 'Your habits and history will not be changed.')) {
              await settings.resetOnboarding();
            }
          })),
        ListTile(leading: const Icon(Icons.info_outline), title: const Text('About HabitFlow'),
          onTap: () => showAboutDialog(context: context, applicationName: 'HabitFlow',
            applicationVersion: '1.0.0', applicationLegalese: 'Build Better Habits, One Day at a Time.',
            children: const [Padding(padding: EdgeInsets.only(top: 16), child: Text(
              'A local-first habit tracker. Habit records stay on this device. '
              'Only the quote request uses the network. Deleting this app may delete its data. '
              'No account or cloud backup is provided.'))])),
      ])),
      const SectionTitle('Archived habits'),
      if (habits.archivedHabits.isEmpty) const Text('No archived habits.'),
      for (final habit in habits.archivedHabits) ListTile(
        title: Text(habit.title), subtitle: const Text('Tap to edit or restore'),
        trailing: const Icon(Icons.unarchive_outlined),
        onTap: () => Navigator.push<void>(context,
          MaterialPageRoute(builder: (_) => AddEditHabitScreen(habit: habit)))),
    ]);
  }
}
