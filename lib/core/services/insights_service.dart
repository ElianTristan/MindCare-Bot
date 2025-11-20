import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class InsightsService {
  static const _phrasesAsset = 'assets/insights/phrases.json';
  static const _prefsKeyPhrase = 'insight_phrase';
  static const _prefsKeyTimestamp = 'insight_timestamp';
  static const _intervalHours = 12;

  List<String>? _cache;

  Future<List<String>> _loadPhrases() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(_phrasesAsset);
    final list = (json.decode(raw) as List).map((e) => e.toString()).toList();
    _cache = list;
    return list;
  }

  Future<String> getCurrentInsight({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final lastTs = prefs.getInt(_prefsKeyTimestamp);
    final lastPhrase = prefs.getString(_prefsKeyPhrase);
    final now = DateTime.now().millisecondsSinceEpoch;

    if (!forceRefresh && lastTs != null && lastPhrase != null) {
      final elapsedHours = (now - lastTs) / (1000 * 60 * 60);
      if (elapsedHours < _intervalHours) {
        return lastPhrase;
      }
    }

    final phrases = await _loadPhrases();
    final rand = Random();
    final phrase = phrases[rand.nextInt(phrases.length)];

    await prefs.setString(_prefsKeyPhrase, phrase);
    await prefs.setInt(_prefsKeyTimestamp, now);
    return phrase;
  }
}
