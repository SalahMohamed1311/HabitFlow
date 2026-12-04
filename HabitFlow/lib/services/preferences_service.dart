import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._preferences);
  final SharedPreferences _preferences;

  String get theme => _preferences.getString('theme') ?? 'system';
  bool get onboardingComplete =>
      _preferences.getBool('onboarding_complete') ?? false;
  bool get notificationsEnabled =>
      _preferences.getBool('notifications_enabled') ?? false;
  String? get quoteJson => _preferences.getString('quote_json');
  String? get quoteDate => _preferences.getString('quote_date');

  Future<void> _check(Future<bool> result) async {
    if (!await result) throw StateError('Settings could not be saved.');
  }

  Future<void> setTheme(String value) =>
      _check(_preferences.setString('theme', value));
  Future<void> setOnboardingComplete(bool value) =>
      _check(_preferences.setBool('onboarding_complete', value));
  Future<void> setNotificationsEnabled(bool value) =>
      _check(_preferences.setBool('notifications_enabled', value));
  Future<void> cacheQuote(String json, String date) async {
    // Write the payload before its validity date, so an interrupted write
    // cannot mark yesterday's payload as a successfully fetched new quote.
    await _check(_preferences.setString('quote_json', json));
    await _check(_preferences.setString('quote_date', date));
  }
}
