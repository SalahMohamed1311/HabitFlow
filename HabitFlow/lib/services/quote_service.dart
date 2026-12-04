import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote_model.dart';
import '../utils/date_utils.dart';
import 'preferences_service.dart';

class QuoteResult {
  const QuoteResult(this.quote, {this.isFallback = false, this.message});
  final Quote quote;
  final bool isFallback;
  final String? message;
}

class QuoteService {
  QuoteService(this.preferences, {http.Client? client})
      : _client = client ?? http.Client();
  final PreferencesService preferences;
  final http.Client _client;
  static final endpoint = Uri.https('dummyjson.com', '/quotes/random');

  Quote? _cached() {
    try {
      final value = preferences.quoteJson;
      if (value == null) return null;
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, dynamic>) return null;
      return Quote.fromJson(decoded);
    } on FormatException {
      return null;
    }
  }

  Future<QuoteResult> daily(DateTime now, {bool refresh = false}) async {
    final cached = _cached();
    if (!refresh && cached != null && preferences.quoteDate == HabitDates.key(now)) {
      return QuoteResult(cached);
    }
    try {
      final response = await _client.get(endpoint,
          headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}', endpoint);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object');
      }
      final quote = Quote.fromJson(decoded);
      try {
        await preferences.cacheQuote(jsonEncode(quote.toJson()), HabitDates.key(now));
      } catch (_) {
        return QuoteResult(quote, message: 'Quote loaded, but could not be cached.');
      }
      return QuoteResult(quote);
    } on TimeoutException {
      return QuoteResult(cached ?? Quote.fallback, isFallback: true,
          message: 'Connection timed out. Showing a saved or offline quote.');
    } catch (_) {
      return QuoteResult(cached ?? Quote.fallback, isFallback: true,
          message: 'Quote unavailable. Showing a saved or offline quote.');
    }
  }

  void dispose() => _client.close();
}
