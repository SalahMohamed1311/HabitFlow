import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/common.dart';
import 'add_edit_habit_screen.dart';
import 'home_screen.dart';
import 'statistics_screen.dart';
import 'calendar_screen.dart';
import 'categories_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  static const _titles = ['Today', 'Insights', 'History', 'Categories', 'Settings'];
  static const _icons = [Icons.grid_view_rounded, Icons.bar_chart_rounded,
    Icons.calendar_month_rounded, Icons.category_outlined, Icons.tune_rounded];
  static const _pages = [HomeScreen(), StatisticsScreen(), CalendarScreen(), CategoriesScreen(), SettingsScreen()];
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<HabitProvider>().resume();
  }
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    final wide = MediaQuery.sizeOf(context).width >= 760;
    Widget body;
    if (provider.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      body = Center(child: EmptyState(title: 'Let’s try again', message: provider.error!,
        action: FilledButton(onPressed: provider.reload, child: const Text('Retry loading'))));
    } else {
      body = ContentWidth(child: IndexedStack(index: _index, children: _pages));
    }
    return Scaffold(
      appBar: AppBar(title: Text('HabitFlow / ${_titles[_index]}',
        style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: const [Padding(padding: EdgeInsets.only(right: 20), child: Icon(Icons.eco_outlined))]),
      body: SafeArea(child: Row(children: [
        if (wide) NavigationRail(selectedIndex: _index,
          labelType: NavigationRailLabelType.all,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [for (var i = 0; i < _titles.length; i++)
            NavigationRailDestination(icon: Icon(_icons[i]), label: Text(_titles[i]))]),
        Expanded(child: body),
      ])),
      bottomNavigationBar: wide ? null : NavigationBar(selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [for (var i = 0; i < _titles.length; i++)
          NavigationDestination(icon: Icon(_icons[i]), label: _titles[i])]),
      floatingActionButton: _index == 0 && !provider.loading && provider.error == null
        ? FloatingActionButton.extended(onPressed: () => Navigator.push<void>(context,
            MaterialPageRoute(builder: (_) => const AddEditHabitScreen())),
          icon: const Icon(Icons.add), label: const Text('New habit')) : null,
    );
  }
}
