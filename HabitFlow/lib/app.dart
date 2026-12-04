import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database/database_helper.dart';
import 'providers/habit_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/preferences_service.dart';
import 'services/quote_service.dart';
import 'utils/app_theme.dart';

class HabitFlowBootstrap extends StatefulWidget {
  const HabitFlowBootstrap({super.key});
  @override
  State<HabitFlowBootstrap> createState() => _HabitFlowBootstrapState();
}

class _HabitFlowBootstrapState extends State<HabitFlowBootstrap> {
  late Future<SharedPreferences> _preferences;
  @override
  void initState() { super.initState(); _preferences = SharedPreferences.getInstance(); }
  @override
  Widget build(BuildContext context) => FutureBuilder<SharedPreferences>(
    future: _preferences,
    builder: (context, snapshot) {
      final preferences = snapshot.data;
      if (preferences != null) return HabitFlowApp(preferences: preferences);
      return MaterialApp(debugShowCheckedModeBanner: false,
        theme: AppTheme.theme(Brightness.light),
        home: snapshot.hasError ? Scaffold(body: Center(child: Padding(
          padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Settings could not be opened. Your data has not been erased.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => setState(() => _preferences = SharedPreferences.getInstance()), child: const Text('Retry')),
          ])))) : const SplashScreen());
    },
  );
}

class HabitFlowApp extends StatefulWidget {
  const HabitFlowApp({super.key, required this.preferences});
  final SharedPreferences preferences;
  @override
  State<HabitFlowApp> createState() => _HabitFlowAppState();
}
class _HabitFlowAppState extends State<HabitFlowApp> {
  late final DatabaseHelper _database;
  late final PreferencesService _preferences;
  late final NotificationService _notifications;
  @override
  void initState() {
    super.initState();
    _database = DatabaseHelper();
    _preferences = PreferencesService(widget.preferences);
    _notifications = NotificationService();
  }
  @override
  void dispose() { unawaited(_database.close()); super.dispose(); }
  @override
  Widget build(BuildContext context) => MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => ThemeProvider(_preferences)),
    ChangeNotifierProvider(create: (_) => SettingsProvider(_preferences, _notifications)),
    ChangeNotifierProvider(create: (_) => HabitProvider(_database,
      QuoteService(_preferences), _notifications, _preferences)..initialize(), lazy: false),
  ], child: Consumer<ThemeProvider>(builder: (context, theme, child) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'HabitFlow', themeMode: theme.mode,
    theme: AppTheme.theme(Brightness.light), darkTheme: AppTheme.theme(Brightness.dark),
    home: const _EntryGate(),
  )));
}

class _EntryGate extends StatefulWidget {
  const _EntryGate();
  @override
  State<_EntryGate> createState() => _EntryGateState();
}
class _EntryGateState extends State<_EntryGate> {
  Timer? _timer;
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _ready = true);
    });
  }
  @override
  void dispose() { _timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final complete = context.watch<SettingsProvider>().onboardingComplete;
    return AnimatedSwitcher(duration: const Duration(milliseconds: 400),
      child: !_ready ? const SplashScreen() :
        !complete ? const OnboardingScreen() : const AppShell());
  }
}
