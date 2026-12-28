import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/auth_user.dart';
import '../models/game_score.dart';
import '../models/practice_attempt.dart';
import 'storage_service.dart';

/// Record counts across Proniva's structured local database tables.
class DatabaseSummary {
  const DatabaseSummary({
    required this.usersCount,
    required this.progressCount,
    required this.quizScoresCount,
    required this.bookmarksCount,
    required this.achievementsCount,
  });

  final int usersCount;
  final int progressCount;
  final int quizScoresCount;
  final int bookmarksCount;
  final int achievementsCount;
}

/// Structured, offline-first local document database storing normalized tables
/// for user accounts, learning progress, quiz scores, bookmarks, and achievements.
class PronivaDatabaseService implements StorageService {
  PronivaDatabaseService({SharedPreferences? prefs}) : _injectedPrefs = prefs;

  static const String databaseKey = 'proniva_database_v2';

  final SharedPreferences? _injectedPrefs;

  Future<SharedPreferences> _prefs() async =>
      _injectedPrefs ?? await SharedPreferences.getInstance();

  Future<Map<String, dynamic>> _readDb() async {
    final prefs = await _prefs();
    final raw = prefs.getString(databaseKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    // Migrate any legacy v1 SharedPreferences keys on first run.
    final legacy = SharedPreferencesStorageService();
    final users = await legacy.loadUsers();
    final currentEmail = await legacy.loadCurrentUserEmail();
    final attempts = await legacy.loadAttempts();
    final daily = await legacy.loadDailyCompletions();
    final scores = await legacy.loadGameScores();
    final conversations = await legacy.loadCompletedConversations();
    final bookmarks = await legacy.loadBookmarkedTopicIds();
    final achievements = await legacy.loadUnlockedAchievementIds();
    final settings = await legacy.loadSettings();

    final db = <String, dynamic>{
      'users': users.map((u) => u.toJson()).toList(),
      'active_session': currentEmail,
      'learning_progress': attempts.map((a) => a.toJson()).toList(),
      'daily_completions': daily,
      'quiz_scores': scores.map((s) => s.toJson()).toList(),
      'completed_conversations': conversations,
      'bookmarks': bookmarks,
      'achievements': achievements,
      'settings': settings.toJson(),
    };
    await _writeDb(db);
    return db;
  }

  Future<void> _writeDb(Map<String, dynamic> db) async {
    final prefs = await _prefs();
    await prefs.setString(databaseKey, jsonEncode(db));
  }

  Future<DatabaseSummary> getSummary() async {
    final db = await _readDb();
    final users = (db['users'] as List?) ?? const [];
    final progress = (db['learning_progress'] as List?) ?? const [];
    final gameScores = (db['quiz_scores'] as List?) ?? const [];
    final quizAttempts = progress.where((item) {
      return item is Map && item['mode'] == PracticeMode.quiz.name;
    }).length;
    final bookmarks = (db['bookmarks'] as List?) ?? const [];
    final achievements = (db['achievements'] as List?) ?? const [];

    return DatabaseSummary(
      usersCount: users.length,
      progressCount: progress.length,
      quizScoresCount: quizAttempts + gameScores.length,
      bookmarksCount: bookmarks.length,
      achievementsCount: achievements.length,
    );
  }

  @override
  Future<List<PracticeAttempt>> loadAttempts() async {
    final db = await _readDb();
    final raw = (db['learning_progress'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PracticeAttempt.fromJson)
        .toList();
  }

  @override
  Future<void> saveAttempts(List<PracticeAttempt> attempts) async {
    final db = await _readDb();
    db['learning_progress'] = attempts.map((a) => a.toJson()).toList();
    await _writeDb(db);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final db = await _readDb();
    final raw = db['settings'];
    if (raw is Map<String, dynamic>) {
      return AppSettings.fromJson(raw);
    }
    return const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final db = await _readDb();
    db['settings'] = settings.toJson();
    await _writeDb(db);
  }

  @override
  Future<Map<String, List<String>>> loadDailyCompletions() async {
    final db = await _readDb();
    final raw = db['daily_completions'];
    if (raw is! Map) return {};
    final result = <String, List<String>>{};
    for (final entry in raw.entries) {
      if (entry.key is String && entry.value is List) {
        result[entry.key as String] =
            (entry.value as List).whereType<String>().toList();
      }
    }
    return result;
  }

  @override
  Future<void> saveDailyCompletions(
    Map<String, List<String>> completions,
  ) async {
    final db = await _readDb();
    db['daily_completions'] = completions;
    await _writeDb(db);
  }

  @override
  Future<List<GameScoreRecord>> loadGameScores() async {
    final db = await _readDb();
    final raw = (db['quiz_scores'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(GameScoreRecord.fromJson)
        .toList();
  }

  @override
  Future<void> saveGameScores(List<GameScoreRecord> scores) async {
    final db = await _readDb();
    db['quiz_scores'] = scores.map((s) => s.toJson()).toList();
    await _writeDb(db);
  }

  @override
  Future<List<String>> loadCompletedConversations() async {
    final db = await _readDb();
    final raw = (db['completed_conversations'] as List?) ?? const [];
    return raw.whereType<String>().toList();
  }

  @override
  Future<void> saveCompletedConversations(List<String> conversationIds) async {
    final db = await _readDb();
    db['completed_conversations'] = conversationIds;
    await _writeDb(db);
  }

  @override
  Future<List<AuthUser>> loadUsers() async {
    final db = await _readDb();
    final raw = (db['users'] as List?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AuthUser.fromJson)
        .toList();
  }

  @override
  Future<void> saveUsers(List<AuthUser> users) async {
    final db = await _readDb();
    db['users'] = users.map((u) => u.toJson()).toList();
    await _writeDb(db);
  }

  @override
  Future<String?> loadCurrentUserEmail() async {
    final db = await _readDb();
    final email = db['active_session'];
    return email is String && email.isNotEmpty ? email : null;
  }

  @override
  Future<void> saveCurrentUserEmail(String? email) async {
    final db = await _readDb();
    db['active_session'] = email;
    await _writeDb(db);
  }

  @override
  Future<List<String>> loadBookmarkedTopicIds() async {
    final db = await _readDb();
    final raw = (db['bookmarks'] as List?) ?? const [];
    return raw.whereType<String>().toList();
  }

  @override
  Future<void> saveBookmarkedTopicIds(List<String> topicIds) async {
    final db = await _readDb();
    db['bookmarks'] = topicIds;
    await _writeDb(db);
  }

  @override
  Future<List<String>> loadUnlockedAchievementIds() async {
    final db = await _readDb();
    final raw = (db['achievements'] as List?) ?? const [];
    return raw.whereType<String>().toList();
  }

  @override
  Future<void> saveUnlockedAchievementIds(List<String> achievementIds) async {
    final db = await _readDb();
    db['achievements'] = achievementIds;
    await _writeDb(db);
  }

  @override
  Future<void> clearAttempts() async {
    final db = await _readDb();
    db['learning_progress'] = <dynamic>[];
    db['daily_completions'] = <String, dynamic>{};
    db['quiz_scores'] = <dynamic>[];
    db['completed_conversations'] = <dynamic>[];
    db['achievements'] = <dynamic>[];
    await _writeDb(db);
  }
}
