import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'scoring_engine.dart';

class StorageService {
  static const String _resultsKey = 'tez_match_results';
  static const String _configKey = 'tez_scoring_config';

  static Future<void> saveResults(
    List<MatchResult> results,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = results.map((result) {
      return {
        'teamName': result.teamName,
        'placement': result.placement,
        'kills': result.kills,
      };
    }).toList();

    await prefs.setString(_resultsKey, jsonEncode(data));
  }

  static Future<List<MatchResult>> loadResults() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getString(_resultsKey);

    if (saved == null) return [];

    try {
      final List<dynamic> data = jsonDecode(saved);

      return data.map((item) {
        return MatchResult(
          teamName: item['teamName'] as String,
          placement: item['placement'] as int,
          kills: item['kills'] as int,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveConfig(
    ScoringConfig config,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'killPoint': config.killPoint,
      'placementPoints': config.placementPoints.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
    };

    await prefs.setString(_configKey, jsonEncode(data));
  }

  static Future<ScoringConfig> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getString(_configKey);

    if (saved == null) return ScoringConfig();

    try {
      final data = jsonDecode(saved);

      final rawPoints =
          Map<String, dynamic>.from(data['placementPoints']);

      return ScoringConfig(
        killPoint: data['killPoint'] as int,
        placementPoints: rawPoints.map(
          (key, value) => MapEntry(
            int.parse(key),
            value as int,
          ),
        ),
      );
    } catch (_) {
      return ScoringConfig();
    }
  }
}
