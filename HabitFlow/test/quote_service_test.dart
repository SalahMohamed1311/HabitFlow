import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habitflow/services/preferences_service.dart';
import 'package:habitflow/services/quote_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PreferencesService preferences;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = PreferencesService(await SharedPreferences.getInstance());
  });
  test('valid response is parsed and reused on the same local date', () async {
    var calls = 0;
    final service = QuoteService(preferences, client: MockClient((request) async {
      calls++;
      expect(request.url, QuoteService.endpoint);
      return http.Response('{"id":1,"quote":"Keep going","author":"A"}', 200);
    }));
    addTearDown(service.dispose);
    expect((await service.daily(DateTime(2026, 1, 1))).quote.text, 'Keep going');
    await service.daily(DateTime(2026, 1, 1, 23));
    expect(calls, 1);
  });
  test('invalid JSON and HTTP failure use local fallback', () async {
    for (final response in [http.Response('[]', 200), http.Response('error', 503),
      http.Response('{broken', 200), http.Response('{"id":2}', 200)]) {
      final service = QuoteService(preferences, client: MockClient((_) async => response));
      final result = await service.daily(DateTime(2026, 1, 1));
      expect(result.isFallback, true);
      expect(result.quote.author, 'HabitFlow');
      service.dispose();
    }
  });
  test('network failure uses previously cached quote', () async {
    await preferences.cacheQuote('{"id":1,"quote":"Saved","author":"A"}', '2026-01-01');
    final service = QuoteService(preferences, client: MockClient((_) async {
      throw http.ClientException('offline');
    }));
    addTearDown(service.dispose);
    final result = await service.daily(DateTime(2026, 1, 2));
    expect(result.quote.text, 'Saved');
    expect(result.isFallback, true);
  });
}
