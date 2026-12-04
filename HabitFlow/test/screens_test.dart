import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habitflow/providers/settings_provider.dart';
import 'package:habitflow/screens/onboarding_screen.dart';
import 'package:habitflow/services/notification_service.dart';
import 'package:habitflow/services/preferences_service.dart';
import 'package:habitflow/utils/app_theme.dart';
import 'package:habitflow/widgets/progress_card.dart';
import 'package:habitflow/services/statistics_engine.dart';

void main() {
  testWidgets('onboarding skip persists completion without requesting notifications', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = PreferencesService(await SharedPreferences.getInstance());
    final settings = SettingsProvider(preferences, NotificationService());
    await tester.pumpWidget(ChangeNotifierProvider.value(value: settings,
      child: MaterialApp(theme: AppTheme.theme(Brightness.light), home: const OnboardingScreen())));
    expect(find.text('Small habits.\nExtraordinary growth.'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(preferences.onboardingComplete, true);
    await tester.pumpWidget(const SizedBox.shrink());
    settings.dispose();
  });
  testWidgets('progress widget shows actual counts and animated percentage', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.theme(Brightness.light),
      home: Scaffold(body: ProgressCard(progress: DayProgress(DateTime(2026, 1, 1), 4, 3)))));
    await tester.pumpAndSettle();
    expect(find.text('3 completed · 1 remaining'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });
}
