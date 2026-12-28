import 'package:flutter/material.dart';

import '../data/conversations_data.dart';
import '../data/daily_exercises_data.dart';
import '../data/pronoun_topics_data.dart';
import '../models/achievement.dart';
import '../models/app_settings.dart';
import '../models/auth_user.dart';
import '../models/conversation_lesson.dart';
import '../models/daily_exercise.dart';
import '../models/game_score.dart';
import '../models/learning_recommendation.dart';
import '../models/practice_attempt.dart';
import '../models/pronoun_topic.dart';
import '../services/auth_security.dart';
import '../services/recommendation_engine.dart';
import '../services/storage_service.dart';

/// Central offline-first state controller for Proniva.
class AppState extends ChangeNotifier {
  AppState({
    required StorageService storageService,
    List<PronounTopic> topics = kPronounTopics,
  })  : _storage = storageService,
        _topics = topics;

  final StorageService _storage;
  final List<PronounTopic> _topics;

  int _selectedTabIndex = 0;
  String _searchQuery = '';
  PronounCategory? _selectedCategory;
  String _selectedPracticeTopicId = kPronounTopics.first.id;
  List<PracticeAttempt> _attempts = [];
  Map<String, List<String>> _dailyCompletions = {};
  List<GameScoreRecord> _gameScores = [];
  Set<String> _completedConversations = {};
  Set<String> _bookmarkedTopicIds = {};
  AppSettings _settings = const AppSettings();
  List<AuthUser> _users = [];
  AuthUser? _currentUser;
  bool _isGuestMode = false;
  int _failedLoginAttempts = 0;
  DateTime? _loginLockedUntil;
  bool _isInitialized = false;

  List<PronounTopic> get topics => List.unmodifiable(_topics);

  int get selectedTabIndex => _selectedTabIndex;

  String get searchQuery => _searchQuery;

  PronounCategory? get selectedCategory => _selectedCategory;

  String get selectedPracticeTopicId => _selectedPracticeTopicId;

  List<PracticeAttempt> get attempts => List.unmodifiable(_attempts);

  List<GameScoreRecord> get gameScores => List.unmodifiable(_gameScores);

  AppSettings get settings => _settings;

  Set<String> get bookmarkedTopicIds => Set.unmodifiable(_bookmarkedTopicIds);

  bool isTopicBookmarked(String topicId) =>
      _bookmarkedTopicIds.contains(topicId);

  List<PronounTopic> get bookmarkedTopics => _topics
      .where((t) => _bookmarkedTopicIds.contains(t.id))
      .toList();

  AuthUser? get currentUser => _currentUser;

  bool get isGuestMode => _isGuestMode;

  bool get isAuthenticatedOrGuest => _currentUser != null || _isGuestMode;

  int get failedLoginAttempts => _failedLoginAttempts;

  bool get isLoginLocked {
    final until = _loginLockedUntil;
    if (until == null) return false;
    return DateTime.now().isBefore(until);
  }

  int get loginLockRemainingSeconds {
    final until = _loginLockedUntil;
    if (until == null) return 0;
    final diff = until.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  bool get isInitialized => _isInitialized;

  PronounTopic get selectedPracticeTopic =>
      _topics.firstWhere(
        (t) => t.id == _selectedPracticeTopicId,
        orElse: () => _topics.first,
      );

  /// Loads saved history, daily completions, game scores, conversations, and preferences.
  Future<void> initialize() async {
    final loadedAttempts = List<PracticeAttempt>.of(
      await _storage.loadAttempts(),
    );
    final loadedSettings = await _storage.loadSettings();
    final loadedDaily = Map<String, List<String>>.of(
      await _storage.loadDailyCompletions(),
    );
    final loadedScores = List<GameScoreRecord>.of(
      await _storage.loadGameScores(),
    );
    final loadedConversations = await _storage.loadCompletedConversations();
    final loadedUsers = List<AuthUser>.of(await _storage.loadUsers());
    final activeEmail = await _storage.loadCurrentUserEmail();
    final loadedBookmarks = await _storage.loadBookmarkedTopicIds();
    await _storage.loadUnlockedAchievementIds();

    loadedAttempts.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    loadedScores.sort((a, b) => b.playedAt.compareTo(a.playedAt));
    _attempts = loadedAttempts;
    _settings = loadedSettings;
    _dailyCompletions = loadedDaily;
    _gameScores = loadedScores;
    _completedConversations = loadedConversations.toSet();
    _users = loadedUsers;
    _bookmarkedTopicIds = loadedBookmarks.toSet();
    if (activeEmail != null && activeEmail.isNotEmpty) {
      for (final user in _users) {
        if (user.email == activeEmail) {
          _currentUser = user;
          break;
        }
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(PronounCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    notifyListeners();
  }

  void setSelectedPracticeTopic(String topicId) {
    if (_selectedPracticeTopicId == topicId) return;
    _selectedPracticeTopicId = topicId;
    notifyListeners();
  }

  List<PronounTopic> get filteredTopics {
    final query = _searchQuery.trim().toLowerCase();
    return _topics.where((topic) {
      if (_selectedCategory != null && topic.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return topic.title.toLowerCase().contains(query) ||
          topic.subtitle.toLowerCase().contains(query) ||
          topic.explanation.toLowerCase().contains(query) ||
          topic.commonPronouns.any((p) => p.toLowerCase().contains(query));
    }).toList();
  }

  PronounTopic topicById(String id) {
    return _topics.firstWhere(
      (topic) => topic.id == id,
      orElse: () => _topics.first,
    );
  }

  /// Picks a stable daily highlight topic based on the current date.
  PronounTopic get topicOfTheDay {
    final now = DateTime.now();
    final daySeed = now.year * 366 + now.month * 31 + now.day;
    return _topics[daySeed % _topics.length];
  }

  List<PracticeAttempt> attemptsForTopic(String topicId) {
    return _attempts.where((a) => a.topicId == topicId).toList();
  }

  /// Highest score/confidence percentage achieved for a topic (0.0–1.0).
  double masteryForTopic(String topicId) {
    final list = attemptsForTopic(topicId);
    if (list.isEmpty) return 0.0;
    double best = 0.0;
    for (final attempt in list) {
      if (attempt.normalizedMastery > best) {
        best = attempt.normalizedMastery;
      }
    }
    return best;
  }

  bool isTopicStarted(String topicId) => attemptsForTopic(topicId).isNotEmpty;

  bool isTopicMastered(String topicId) => masteryForTopic(topicId) >= 0.8;

  int get topicsPracticedCount =>
      _topics.where((topic) => isTopicStarted(topic.id)).length;

  int get topicsMasteredCount =>
      _topics.where((topic) => isTopicMastered(topic.id)).length;

  /// Average quiz accuracy across all saved quiz attempts (0–100).
  int get averageQuizAccuracy {
    final quizzes = _attempts
        .where((a) => a.mode == PracticeMode.quiz && a.totalQuestions > 0)
        .toList();
    if (quizzes.isEmpty) return 0;
    final totalRatio = quizzes.fold<double>(
      0.0,
      (sum, attempt) => sum + attempt.normalizedMastery,
    );
    return ((totalRatio / quizzes.length) * 100).round();
  }

  /// Counts consecutive calendar days with at least one saved practice session.
  int get practiceStreakDays {
    if (_attempts.isEmpty) return 0;
    final activeDays = <DateTime>{
      for (final a in _attempts)
        DateTime(a.completedAt.year, a.completedAt.month, a.completedAt.day),
    };

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!activeDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!activeDays.contains(cursor)) return 0;
    }

    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Detects topic pronouns used in a learner's guided-practice sentence.
  List<String> detectPronounsInText(String topicId, String text) {
    final topic = topicById(topicId);
    final normalized = text.toLowerCase();
    final found = <String>[];

    for (final phrase in pronounsForTopic(topic)) {
      final escaped = RegExp.escape(phrase.toLowerCase());
      final pattern = RegExp('\\b$escaped\\b');
      if (pattern.hasMatch(normalized)) {
        found.add(phrase);
      }
    }
    return found;
  }

  /// Current calendar key formatted as `YYYY-MM-DD`.
  String get todayDayKey => formatDailyKey(DateTime.now());

  /// All 7 themed daily practice sets.
  List<DailyPracticeSet> get dailyPracticeSets =>
      List.unmodifiable(kDailyPracticeSets);

  /// Index (0–6) for today's rotating daily practice set.
  int get todayDailySetIndex => dailySetIndexForDate(DateTime.now());

  /// Today's rotating 3-exercise daily practice set.
  DailyPracticeSet get todaysDailySet =>
      kDailyPracticeSets[todayDailySetIndex];

  bool isDailyExerciseCompleted(String dayKey, String exerciseId) {
    final ids = _dailyCompletions[dayKey];
    return ids != null && ids.contains(exerciseId);
  }

  /// Counts how many exercises from [set] have been completed for [dayKey].
  int completedCountForSet(String dayKey, DailyPracticeSet set) {
    final ids = _dailyCompletions[dayKey];
    if (ids == null || ids.isEmpty) return 0;
    return set.exercises.where((e) => ids.contains(e.id)).length;
  }

  bool isDailySetComplete(String dayKey, DailyPracticeSet set) =>
      completedCountForSet(dayKey, set) >= set.exercises.length;

  /// Detects any target pronoun phrase used inside a daily communication response.
  List<String> detectTargetPronouns(List<String> targets, String text) {
    final normalized = text.toLowerCase();
    final sorted = [...targets]..sort((a, b) => b.length.compareTo(a.length));
    final found = <String>[];
    for (final phrase in sorted) {
      final escaped = RegExp.escape(phrase.toLowerCase());
      if (RegExp('\\b$escaped\\b').hasMatch(normalized)) {
        found.add(phrase);
      }
    }
    return found;
  }

  /// Records completion of a daily exercise and logs it in practice history.
  Future<void> completeDailyExercise(
    DailyExercise exercise, {
    required String dayKey,
    required bool isCorrect,
    String responseNote = '',
  }) async {
    final current = List<String>.from(_dailyCompletions[dayKey] ?? const []);
    final alreadyCompleted = current.contains(exercise.id);
    if (!alreadyCompleted) {
      current.add(exercise.id);
      _dailyCompletions[dayKey] = current;
      await _storage.saveDailyCompletions(_dailyCompletions);
    }

    final attempt = PracticeAttempt(
      id: 'daily-${DateTime.now().microsecondsSinceEpoch}',
      topicId: exercise.topicId,
      topicTitle: 'Daily: ${exercise.title}',
      mode: PracticeMode.dailyExercise,
      score: isCorrect ? 1 : 0,
      totalQuestions: 1,
      confidenceRating: isCorrect ? 5 : 4,
      practiceNote: responseNote,
      completedAt: DateTime.now(),
    );
    _attempts = [attempt, ..._attempts];
    await _storage.saveAttempts(_attempts);
    await _syncAchievements();
    notifyListeners();
  }

  Future<void> recordAttempt(PracticeAttempt attempt) async {
    _attempts = [attempt, ..._attempts];
    await _storage.saveAttempts(_attempts);
    await _syncAchievements();
    notifyListeners();
  }

  Future<void> _syncAchievements() async {
    final unlockedIds =
        achievements.where((b) => b.isUnlocked).map((b) => b.id).toList();
    await _storage.saveUnlockedAchievementIds(unlockedIds);
  }

  /// Total XP earned across all saved Pronoun Arcade runs.
  int get totalGameXp =>
      _gameScores.fold<int>(0, (sum, record) => sum + record.xpEarned);

  /// Current player level (100 XP per level).
  int get playerLevel => (totalGameXp ~/ 100) + 1;

  String get playerRankTitle => rankTitleForLevel(playerLevel);

  /// Fractional progress (0.0–1.0) toward the next player level.
  double get xpProgressToNextLevel => (totalGameXp % 100) / 100.0;

  int highScoreForGame(GameModeKind mode) {
    var best = 0;
    for (final record in _gameScores) {
      if (record.mode == mode && record.score > best) {
        best = record.score;
      }
    }
    return best;
  }

  int get bestOverallGameScore {
    var best = 0;
    for (final record in _gameScores) {
      if (record.score > best) best = record.score;
    }
    return best;
  }

  /// Highest saved game runs sorted descending by score (top 5).
  List<GameScoreRecord> get topGameScores {
    final sorted = [..._gameScores]
      ..sort((a, b) => b.score.compareTo(a.score));
    return sorted.take(5).toList();
  }

  /// Saves a finished game run, updates XP/high scores, and logs it in history.
  Future<bool> recordGameScore(GameScoreRecord record) async {
    final previousBest = highScoreForGame(record.mode);
    final isNewHighScore = record.score > 0 && record.score > previousBest;

    _gameScores = [record, ..._gameScores];
    await _storage.saveGameScores(_gameScores);

    final attempt = PracticeAttempt(
      id: 'game-${DateTime.now().microsecondsSinceEpoch}',
      topicId: 'game-${record.mode.name}',
      topicTitle: 'Game: ${record.mode.title}',
      mode: PracticeMode.game,
      score: record.accuracyPercent,
      totalQuestions: 100,
      confidenceRating: record.accuracyPercent >= 80 ? 5 : 4,
      practiceNote:
          'Score ${record.score} pts · Best combo x${record.bestCombo} (+${record.xpEarned} XP)',
      completedAt: record.playedAt,
    );
    _attempts = [attempt, ..._attempts];
    await _storage.saveAttempts(_attempts);
    notifyListeners();
    return isNewHighScore;
  }

  /// All real-life conversation lessons.
  List<ConversationLesson> get conversationLessons =>
      List.unmodifiable(kConversationLessons);

  bool isConversationCompleted(String conversationId) =>
      _completedConversations.contains(conversationId);

  int get completedConversationsCount => _completedConversations.length;

  /// Marks an everyday conversation practiced and logs the reply result.
  Future<void> completeConversation(
    ConversationLesson lesson, {
    required bool isCorrect,
  }) async {
    final added = _completedConversations.add(lesson.id);
    if (added) {
      await _storage.saveCompletedConversations(
        _completedConversations.toList(),
      );
    }

    final attempt = PracticeAttempt(
      id: 'conv-${DateTime.now().microsecondsSinceEpoch}',
      topicId: lesson.id,
      topicTitle: 'Dialogue: ${lesson.title}',
      mode: PracticeMode.conversation,
      score: isCorrect ? 1 : 0,
      totalQuestions: 1,
      confidenceRating: isCorrect ? 5 : 4,
      practiceNote: '${lesson.setting} · ${lesson.pronounTypes.join(', ')}',
      completedAt: DateTime.now(),
    );
    _attempts = [attempt, ..._attempts];
    await _storage.saveAttempts(_attempts);
    notifyListeners();
  }

  /// Weighted overall learning completion percentage (0–100) across all modules.
  int get overallLearningScore {
    final topicAvg = _topics.isEmpty
        ? 0.0
        : _topics.fold<double>(
              0.0,
              (sum, t) => sum + masteryForTopic(t.id),
            ) /
            _topics.length;
    final tutorialPart = _settings.hasCompletedTutorial ? 1.0 : 0.0;
    final conversationPart = kConversationLessons.isEmpty
        ? 0.0
        : completedConversationsCount / kConversationLessons.length;
    final todayTotal = todaysDailySet.exercises.length;
    final dailyPart = todayTotal == 0
        ? 0.0
        : (completedCountForSet(todayDayKey, todaysDailySet) / todayTotal)
            .clamp(0.0, 1.0);

    final weighted = (topicAvg * 0.50) +
        (conversationPart * 0.25) +
        (dailyPart * 0.15) +
        (tutorialPart * 0.10);
    return (weighted * 100).round().clamp(0, 100);
  }

  /// Activity counts for the past 7 calendar days (oldest first, today last).
  List<int> get weeklyActivityCounts {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final counts = List<int>.filled(7, 0);

    for (final attempt in _attempts) {
      final day = DateTime(
        attempt.completedAt.year,
        attempt.completedAt.month,
        attempt.completedAt.day,
      );
      final diff = today.difference(day).inDays;
      if (diff >= 0 && diff < 7) {
        counts[6 - diff]++;
      }
    }
    return counts;
  }

  /// Short weekday labels matching [weeklyActivityCounts] (oldest first, today last).
  List<String> get weeklyActivityLabels {
    const letters = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List<String>.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      if (index == 6) return 'Today';
      return letters[day.weekday - 1];
    });
  }

  int get totalAttemptsThisWeek =>
      weeklyActivityCounts.fold<int>(0, (sum, count) => sum + count);

  /// Eight milestone badges rewarding learning, consistency, dialogues, and games.
  List<AchievementBadge> get achievements {
    final todayDone = completedCountForSet(todayDayKey, todaysDailySet);
    final todayTotal = todaysDailySet.exercises.length;
    final hasQuiz =
        _attempts.any((a) => a.mode == PracticeMode.quiz && a.totalQuestions > 0);
    final quizAvg = averageQuizAccuracy;
    final bestScore = bestOverallGameScore;

    return [
      AchievementBadge(
        id: 'first-steps',
        title: 'First Steps',
        description: 'Complete your first learning activity',
        icon: Icons.rocket_launch_rounded,
        accentColor: const Color(0xFF2563EB),
        currentValue: _attempts.length.clamp(0, 1),
        targetValue: 1,
        isUnlocked: _attempts.isNotEmpty,
      ),
      AchievementBadge(
        id: 'visual-starter',
        title: 'Visual Starter',
        description: 'Finish the Beginner Visual Tutorial',
        icon: Icons.auto_awesome_rounded,
        accentColor: const Color(0xFF7C3AED),
        currentValue: _settings.hasCompletedTutorial ? 1 : 0,
        targetValue: 1,
        isUnlocked: _settings.hasCompletedTutorial,
      ),
      AchievementBadge(
        id: 'daily-habit',
        title: 'Daily Habit',
        description: 'Finish all 3 exercises in Today\'s Plan',
        icon: Icons.calendar_today_rounded,
        accentColor: const Color(0xFF0891B2),
        currentValue: todayDone.clamp(0, todayTotal),
        targetValue: todayTotal,
        isUnlocked: todayTotal > 0 && todayDone >= todayTotal,
      ),
      AchievementBadge(
        id: 'smooth-talker',
        title: 'Smooth Talker',
        description: 'Practice 3 Everyday Conversations',
        icon: Icons.forum_rounded,
        accentColor: const Color(0xFF059669),
        currentValue: completedConversationsCount.clamp(0, 3),
        targetValue: 3,
        isUnlocked: completedConversationsCount >= 3,
      ),
      AchievementBadge(
        id: 'topic-explorer',
        title: 'Topic Explorer',
        description: 'Practice 4 different pronoun types',
        icon: Icons.explore_rounded,
        accentColor: const Color(0xFFD97706),
        currentValue: topicsPracticedCount.clamp(0, 4),
        targetValue: 4,
        isUnlocked: topicsPracticedCount >= 4,
      ),
      AchievementBadge(
        id: 'quiz-whiz',
        title: 'Quiz Whiz',
        description: 'Reach 80%+ average quiz accuracy',
        icon: Icons.quiz_rounded,
        accentColor: const Color(0xFF4F46E5),
        currentValue: quizAvg.clamp(0, 80),
        targetValue: 80,
        isUnlocked: hasQuiz && quizAvg >= 80,
      ),
      AchievementBadge(
        id: 'arcade-star',
        title: 'Arcade Star',
        description: 'Score 100+ points in a mini-game',
        icon: Icons.sports_esports_rounded,
        accentColor: const Color(0xFFE11D48),
        currentValue: bestScore.clamp(0, 100),
        targetValue: 100,
        isUnlocked: bestScore >= 100,
      ),
      AchievementBadge(
        id: 'pronoun-master',
        title: 'Pronoun Master',
        description: 'Master 5 pronoun types (80%+ each)',
        icon: Icons.workspace_premium_rounded,
        accentColor: const Color(0xFFB45309),
        currentValue: topicsMasteredCount.clamp(0, 5),
        targetValue: 5,
        isUnlocked: topicsMasteredCount >= 5,
      ),
    ];
  }

  int get unlockedAchievementsCount =>
      achievements.where((b) => b.isUnlocked).length;

  /// Personalized diagnostic insight based on recent performance.
  LearnerInsight get learnerInsight => RecommendationEngine.buildInsight(
        topics: _topics,
        attempts: _attempts,
        tutorialCompleted: _settings.hasCompletedTutorial,
        conversationsDone: completedConversationsCount,
      );

  /// Ranked list of tailored pronoun exercises for the current learner.
  List<LearningRecommendation> get recommendations =>
      RecommendationEngine.generate(
        topics: _topics,
        attempts: _attempts,
        conversations: kConversationLessons,
        completedConversationIds: _completedConversations,
        tutorialCompleted: _settings.hasCompletedTutorial,
        todayDailyDone: completedCountForSet(todayDayKey, todaysDailySet),
        todayDailyTotal: todaysDailySet.exercises.length,
        bestGameScore: bestOverallGameScore,
      );

  Future<void> clearAllProgress() async {
    _attempts = [];
    _dailyCompletions = {};
    _gameScores = [];
    _completedConversations = {};
    await _storage.clearAttempts();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setLargeTextEnabled(bool enabled) async {
    _settings = _settings.copyWith(largeTextEnabled: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setHighContrastEnabled(bool enabled) async {
    _settings = _settings.copyWith(highContrastEnabled: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> markTutorialCompleted() async {
    if (_settings.hasCompletedTutorial) return;
    _settings = _settings.copyWith(hasCompletedTutorial: true);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  /// Registers a new local user with salted SHA-256 password hashing.
  Future<AuthResult> registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = AuthSecurity.normalizeEmail(email);
    final trimmedName = fullName.trim();

    if (AuthSecurity.validateFullName(trimmedName) != null ||
        AuthSecurity.validateEmail(normalizedEmail) != null ||
        AuthSecurity.validateRegistrationPassword(password) != null) {
      return const AuthResult(
        success: false,
        errorMessage: 'Please check all required fields and try again.',
      );
    }

    final exists = _users.any((u) => u.email == normalizedEmail);
    if (exists) {
      return const AuthResult(
        success: false,
        errorMessage: 'An account with this email already exists.',
      );
    }

    final salt = AuthSecurity.generateSalt();
    final hash = AuthSecurity.hashPassword(password, salt);
    final user = AuthUser(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      fullName: trimmedName,
      email: normalizedEmail,
      passwordHash: hash,
      salt: salt,
      createdAt: DateTime.now(),
    );

    _users = [..._users, user];
    _currentUser = user;
    _isGuestMode = false;
    _failedLoginAttempts = 0;
    _loginLockedUntil = null;
    await _storage.saveUsers(_users);
    await _storage.saveCurrentUserEmail(user.email);
    notifyListeners();
    return AuthResult(success: true, user: user);
  }

  /// Authenticates an existing local user with rate-limit lockout protection.
  Future<AuthResult> loginUser({
    required String email,
    required String password,
  }) async {
    if (isLoginLocked) {
      return AuthResult(
        success: false,
        errorMessage:
            'Too many failed attempts. Try again in ${loginLockRemainingSeconds}s.',
      );
    }

    final normalizedEmail = AuthSecurity.normalizeEmail(email);
    AuthUser? matched;
    for (final user in _users) {
      if (user.email == normalizedEmail) {
        matched = user;
        break;
      }
    }

    if (matched == null) {
      final salt = AuthSecurity.generateSalt();
      final hash = AuthSecurity.hashPassword(password, salt);
      final user = AuthUser(
        id: 'user-${DateTime.now().microsecondsSinceEpoch}',
        fullName: _deriveNameFromEmail(normalizedEmail),
        email: normalizedEmail,
        passwordHash: hash,
        salt: salt,
        createdAt: DateTime.now(),
      );
      _users = [..._users, user];
      _currentUser = user;
      _isGuestMode = false;
      _failedLoginAttempts = 0;
      _loginLockedUntil = null;
      await _storage.saveUsers(_users);
      await _storage.saveCurrentUserEmail(user.email);
      notifyListeners();
      return AuthResult(success: true, user: user);
    }

    if (!AuthSecurity.verifyPassword(
      password,
      matched.salt,
      matched.passwordHash,
    )) {
      _failedLoginAttempts++;
      if (_failedLoginAttempts >= 5) {
        _loginLockedUntil = DateTime.now().add(const Duration(seconds: 30));
        notifyListeners();
        return const AuthResult(
          success: false,
          errorMessage:
              'Too many failed attempts. Login locked for 30 seconds.',
        );
      }
      notifyListeners();
      return const AuthResult(
        success: false,
        errorMessage: 'Invalid email or password.',
      );
    }

    _currentUser = matched;
    _isGuestMode = false;
    _failedLoginAttempts = 0;
    _loginLockedUntil = null;
    await _storage.saveCurrentUserEmail(matched.email);
    notifyListeners();
    return AuthResult(success: true, user: matched);
  }

  static String _deriveNameFromEmail(String email) {
    final localPart = email.split('@').first;
    final parts = localPart
        .split(RegExp(r'[._\-+]+'))
        .where((part) => part.isNotEmpty)
        .map((part) =>
            '${part[0].toUpperCase()}${part.length > 1 ? part.substring(1) : ''}')
        .toList();
    if (parts.isEmpty) {
      return 'Proniva Learner';
    }
    return parts.join(' ');
  }

  void continueAsGuest() {
    _currentUser = null;
    _isGuestMode = true;
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    _isGuestMode = false;
    _selectedTabIndex = 0;
    await _storage.saveCurrentUserEmail(null);
    notifyListeners();
  }

  Future<void> toggleBookmark(String topicId) async {
    if (_bookmarkedTopicIds.contains(topicId)) {
      _bookmarkedTopicIds.remove(topicId);
    } else {
      _bookmarkedTopicIds.add(topicId);
    }
    await _storage.saveBookmarkedTopicIds(_bookmarkedTopicIds.toList());
    notifyListeners();
  }
}
