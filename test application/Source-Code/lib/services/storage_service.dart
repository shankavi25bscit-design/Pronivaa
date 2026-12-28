import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/auth_user.dart';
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

  Future<List<AuthUser>> loadUsers();

  Future<void> saveUsers(List<AuthUser> users);

  Future<String?> loadCurrentUserEmail();

  Future<void> saveCurrentUserEmail(String? email);

  Future<List<String>> loadBookmarkedTopicIds();

  Future<void> saveBookmarkedTopicIds(List<String> topicIds);

  Future<List<String>> loadUnlockedAchievementIds();

  Future<void> saveUnlockedAchievementIds(List<String> achievementIds);

  Future<void> clearAttempts();
}

/// Offline-first storage backed by `shared_preferences`.
class SharedPreferencesStorageService implements StorageService {
  static const String attemptsKey = 'proniva_attempts_v1';
  static const String settingsKey = 'proniva_settings_v1';
  static const String dailyKey = 'proniva_daily_v1';
  static const String gameScoresKey = 'proniva_game_scores_v1';
  static const String conversationsKey = 'proniva_conversations_v1';
  static const String usersKey = 'proniva_users_v1';
  static const String currentUserEmailKey = 'proniva_current_user_email_v1';
  static const String bookmarksKey = 'proniva_bookmarks_v1';
  static const String achievementsKey = 'proniva_achievements_v1';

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
  Future<List<AuthUser>> loadUsers() async {
    final prefs = await _prefs();
    final raw = prefs.getString(usersKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AuthUser.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveUsers(List<AuthUser> users) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(usersKey, encoded);
  }

  @override
  Future<String?> loadCurrentUserEmail() async {
    final prefs = await _prefs();
    return prefs.getString(currentUserEmailKey);
  }

  @override
  Future<void> saveCurrentUserEmail(String? email) async {
    final prefs = await _prefs();
    if (email == null || email.isEmpty) {
      await prefs.remove(currentUserEmailKey);
    } else {
      await prefs.setString(currentUserEmailKey, email);
    }
  }

  @override
  Future<List<String>> loadBookmarkedTopicIds() async {
    final prefs = await _prefs();
    final raw = prefs.getString(bookmarksKey);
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
  Future<void> saveBookmarkedTopicIds(List<String> topicIds) async {
    final prefs = await _prefs();
    await prefs.setString(bookmarksKey, jsonEncode(topicIds));
  }

  @override
  Future<List<String>> loadUnlockedAchievementIds() async {
    final prefs = await _prefs();
    final raw = prefs.getString(achievementsKey);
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
  Future<void> saveUnlockedAchievementIds(List<String> achievementIds) async {
    final prefs = await _prefs();
    await prefs.setString(achievementsKey, jsonEncode(achievementIds));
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
    List<AuthUser>? initialUsers,
    String? initialCurrentUserEmail,
    List<String>? initialBookmarks,
    List<String>? initialAchievements,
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
            List<String>.from(initialCompletedConversations ?? const []),
        _users = List<AuthUser>.from(initialUsers ?? const []),
        _currentUserEmail = initialCurrentUserEmail,
        _bookmarkedTopicIds = List<String>.from(initialBookmarks ?? const []),
        _unlockedAchievementIds =
            List<String>.from(initialAchievements ?? const []);

  List<PracticeAttempt> _attempts;
  AppSettings _settings;
  Map<String, List<String>> _dailyCompletions;
  List<GameScoreRecord> _gameScores;
  List<String> _completedConversations;
  List<AuthUser> _users;
  String? _currentUserEmail;
  List<String> _bookmarkedTopicIds;
  List<String> _unlockedAchievementIds;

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
  Future<List<AuthUser>> loadUsers() async => List<AuthUser>.unmodifiable(_users);

  @override
  Future<void> saveUsers(List<AuthUser> users) async {
    _users = List<AuthUser>.from(users);
  }

  @override
  Future<String?> loadCurrentUserEmail() async => _currentUserEmail;

  @override
  Future<void> saveCurrentUserEmail(String? email) async {
    _currentUserEmail = email;
  }

  @override
  Future<List<String>> loadBookmarkedTopicIds() async =>
      List<String>.unmodifiable(_bookmarkedTopicIds);

  @override
  Future<void> saveBookmarkedTopicIds(List<String> topicIds) async {
    _bookmarkedTopicIds = List<String>.from(topicIds);
  }

  @override
  Future<List<String>> loadUnlockedAchievementIds() async =>
      List<String>.unmodifiable(_unlockedAchievementIds);

  @override
  Future<void> saveUnlockedAchievementIds(List<String> achievementIds) async {
    _unlockedAchievementIds = List<String>.from(achievementIds);
  }

  @override
  Future<void> clearAttempts() async {
    _attempts = [];
    _dailyCompletions = {};
    _gameScores = [];
    _completedConversations = [];
  }
}
