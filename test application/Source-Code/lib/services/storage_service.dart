import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/game_score.dart';
import '../models/practice_attempt.dart';

/// Persistence contract so app state works offline and in unit/widget tests.
abstract class StorageService {
  Future<List<PracticeAttempt>> loadAttempts();

  Future<void> saveAttempts(List<PracticeAttempt> attempts);

  Future<AppSettings> loadSettings();

  Future<void> saveSettings(AppSettings settings);

  Future<Map<String, List<String>>> loadDailyCompletions();

  Future<void> saveDailyCompletions(Map<String, List<String>> completions);

  Future<List<GameScoreRecord>> loadGameScores();

  Future<void> saveGameScores(List<GameScoreRecord> scores);

  Future<List<String>> loadCompletedConversations();

  Future<void> saveCompletedConversations(List<String> conversationIds);

  Future<void> clearAttempts();
}

/// Offline-first storage backed by `shared_preferences`.
class SharedPreferencesStorageService implements StorageService {
  static const String attemptsKey = 'proniva_attempts_v1';
  static const String settingsKey = 'proniva_settings_v1';
  static const String dailyKey = 'proniva_daily_v1';
  static const String gameScoresKey = 'proniva_game_scores_v1';
  static const String conversationsKey = 'proniva_conversations_v1';

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  @override
  Future<List<PracticeAttempt>> loadAttempts() async {
    final prefs = await _prefs();
    final raw = prefs.getString(attemptsKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PracticeAttempt.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveAttempts(List<PracticeAttempt> attempts) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(attempts.map((a) => a.toJson()).toList());
    await prefs.setString(attemptsKey, encoded);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _prefs();
    final raw = prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const AppSettings();
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _prefs();
    await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  @override
  Future<Map<String, List<String>>> loadDailyCompletions() async {
    final prefs = await _prefs();
    final raw = prefs.getString(dailyKey);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      final result = <String, List<String>>{};
      for (final entry in decoded.entries) {
        if (entry.value is List) {
          result[entry.key] = (entry.value as List)
              .whereType<String>()
              .toList();
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> saveDailyCompletions(
    Map<String, List<String>> completions,
  ) async {
    final prefs = await _prefs();
    await prefs.setString(dailyKey, jsonEncode(completions));
  }

  @override
  Future<List<GameScoreRecord>> loadGameScores() async {
    final prefs = await _prefs();
    final raw = prefs.getString(gameScoresKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(GameScoreRecord.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveGameScores(List<GameScoreRecord> scores) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(scores.map((s) => s.toJson()).toList());
    await prefs.setString(gameScoresKey, encoded);
  }

  @override
  Future<List<String>> loadCompletedConversations() async {
    final prefs = await _prefs();
    final raw = prefs.getString(conversationsKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<String>().toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveCompletedConversations(List<String> conversationIds) async {
    final prefs = await _prefs();
    await prefs.setString(conversationsKey, jsonEncode(conversationIds));
  }

  @override
  Future<void> clearAttempts() async {
    final prefs = await _prefs();
    await prefs.remove(attemptsKey);
    await prefs.remove(dailyKey);
    await prefs.remove(gameScoresKey);
    await prefs.remove(conversationsKey);
  }
}

/// Deterministic in-memory storage used for unit and widget testing.
class InMemoryStorageService implements StorageService {
  InMemoryStorageService({
    List<PracticeAttempt>? initialAttempts,
    AppSettings initialSettings = const AppSettings(),
    Map<String, List<String>>? initialDailyCompletions,
    List<GameScoreRecord>? initialGameScores,
    List<String>? initialCompletedConversations,
  })  : _attempts = List<PracticeAttempt>.from(initialAttempts ?? const []),
        _settings = initialSettings,
        _dailyCompletions = {
          for (final entry
              in (initialDailyCompletions ?? const <String, List<String>>{})
                  .entries)
            entry.key: List<String>.from(entry.value),
        },
        _gameScores = List<GameScoreRecord>.from(initialGameScores ?? const []),
        _completedConversations =
            List<String>.from(initialCompletedConversations ?? const []);

  List<PracticeAttempt> _attempts;
  AppSettings _settings;
  Map<String, List<String>> _dailyCompletions;
  List<GameScoreRecord> _gameScores;
  List<String> _completedConversations;

  @override
  Future<List<PracticeAttempt>> loadAttempts() async =>
      List<PracticeAttempt>.unmodifiable(_attempts);

  @override
  Future<void> saveAttempts(List<PracticeAttempt> attempts) async {
    _attempts = List<PracticeAttempt>.from(attempts);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<Map<String, List<String>>> loadDailyCompletions() async {
    return {
      for (final entry in _dailyCompletions.entries)
        entry.key: List<String>.from(entry.value),
    };
  }

  @override
  Future<void> saveDailyCompletions(
    Map<String, List<String>> completions,
  ) async {
    _dailyCompletions = {
      for (final entry in completions.entries)
        entry.key: List<String>.from(entry.value),
    };
  }

  @override
  Future<List<GameScoreRecord>> loadGameScores() async =>
      List<GameScoreRecord>.unmodifiable(_gameScores);

  @override
  Future<void> saveGameScores(List<GameScoreRecord> scores) async {
    _gameScores = List<GameScoreRecord>.from(scores);
  }

  @override
  Future<List<String>> loadCompletedConversations() async =>
      List<String>.unmodifiable(_completedConversations);

  @override
  Future<void> saveCompletedConversations(List<String> conversationIds) async {
    _completedConversations = List<String>.from(conversationIds);
  }

  @override
  Future<void> clearAttempts() async {
    _attempts = [];
    _dailyCompletions = {};
    _gameScores = [];
    _completedConversations = [];
  }
}
