import 'package:flutter/foundation.dart';
import '../services/preferences_service.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._preferences, this.notifications);
  final PreferencesService _preferences;
  final NotificationService notifications;
  bool get onboardingComplete => _preferences.onboardingComplete;
  bool get notificationsEnabled => _preferences.notificationsEnabled;

  Future<void> completeOnboarding() async {
    await _preferences.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    await _preferences.setOnboardingComplete(false);
    notifyListeners();
  }

  /// Scheduling itself is performed by HabitProvider after this setting saves.
  Future<void> setNotificationsEnabled(bool enabled) async {
    if (enabled && !await notifications.requestPermission()) {
      throw StateError('Notification permission was not granted. '
          'You can enable it in your device settings.');
    }
    if (!enabled) await notifications.cancelAll();
    await _preferences.setNotificationsEnabled(enabled);
    notifyListeners();
  }
}
