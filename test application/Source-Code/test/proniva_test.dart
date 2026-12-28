import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:proniva/app.dart';
import 'package:proniva/data/advanced_mode_data.dart';
import 'package:proniva/data/beginner_mode_data.dart';
import 'package:proniva/data/daily_challenges_data.dart';
import 'package:proniva/data/fill_in_blank_data.dart';
import 'package:proniva/data/learning_module_data.dart';
import 'package:proniva/data/personal_pronoun_lessons_data.dart';
import 'package:proniva/data/possessive_pronoun_lessons_data.dart';
import 'package:proniva/data/pronunciation_studio_data.dart';
import 'package:proniva/data/situation_conversations_data.dart';
import 'package:proniva/screens/advanced_mode_screen.dart';
import 'package:proniva/screens/beginner_mode_screen.dart';
import 'package:proniva/screens/bookmarks_screen.dart';
import 'package:proniva/screens/daily_practice_screen.dart';
import 'package:proniva/models/gamification_reward.dart';
import 'package:proniva/screens/fill_in_blank_screen.dart';
import 'package:proniva/screens/final_assessment_screen.dart';
import 'package:proniva/screens/gamification_hub_screen.dart';
import 'package:proniva/screens/interactive_quiz_screen.dart';
import 'package:proniva/screens/performance_report_screen.dart';
import 'package:proniva/screens/personal_pronoun_lesson_screen.dart';
import 'package:proniva/screens/possessive_pronoun_lesson_screen.dart';
import 'package:proniva/screens/pronoun_learning_module_screen.dart';
import 'package:proniva/screens/pronunciation_studio_screen.dart';
import 'package:proniva/screens/search_screen.dart';
import 'package:proniva/screens/situation_conversations_screen.dart';
import 'package:proniva/services/auth_security.dart';
import 'package:proniva/services/database_service.dart';
import 'package:proniva/services/pronoun_search_service.dart';
import 'package:proniva/services/pronunciation_service.dart';
import 'package:proniva/widgets/pronoun_learning_cards.dart';
import 'package:proniva/widgets/responsive_layout.dart';
import 'package:proniva/data/beginner_tutorial_data.dart';
import 'package:proniva/data/conversations_data.dart';
import 'package:proniva/data/daily_exercises_data.dart';
import 'package:proniva/data/pronoun_game_data.dart';
import 'package:proniva/data/pronoun_topics_data.dart';
import 'package:proniva/data/sentence_corrections_data.dart';
import 'package:proniva/models/app_settings.dart';
import 'package:proniva/models/daily_exercise.dart';
import 'package:proniva/models/game_score.dart';
import 'package:proniva/models/learning_recommendation.dart';
import 'package:proniva/models/practice_attempt.dart';
import 'package:proniva/models/pronoun_topic.dart';
import 'package:proniva/screens/beginner_tutorial_screen.dart';
import 'package:proniva/screens/conversation_detail_screen.dart';
import 'package:proniva/screens/game_play_screen.dart';
import 'package:proniva/screens/progress_screen.dart';
import 'package:proniva/screens/recommendations_screen.dart';
import 'package:proniva/screens/sentence_correction_screen.dart';
import 'package:proniva/services/storage_service.dart';
import 'package:proniva/state/app_state.dart';

void main() {
  group('Models', () {
    test('AppSettings serializes and restores JSON accurately', () {
      const original = AppSettings(
        themeMode: ThemeMode.dark,
        largeTextEnabled: true,
        hasCompletedTutorial: true,
      );
      final restored = AppSettings.fromJson(original.toJson());
      expect(restored, equals(original));
    });

    test('PracticeAttempt serializes and calculates quiz mastery', () {
      final attempt = PracticeAttempt(
        id: 'attempt-1',
        topicId: 'personal',
        topicTitle: 'Personal Pronouns',
        mode: PracticeMode.quiz,
        score: 3,
        totalQuestions: 4,
        confidenceRating: 4,
        practiceNote: '',
        completedAt: DateTime(2026, 12, 21, 10, 30),
      );
      final restored = PracticeAttempt.fromJson(attempt.toJson());
      expect(restored.topicId, 'personal');
      expect(restored.percentage, 75);
      expect(restored.normalizedMastery, closeTo(0.75, 0.001));
    });

    test('GameScoreRecord serializes JSON and computes XP', () {
      final record = GameScoreRecord(
        id: 'score-1',
        mode: GameModeKind.typeMatcher,
        score: 80,
        bestCombo: 4,
        accuracyPercent: 100,
        roundsPlayed: 6,
        playedAt: DateTime(2026, 12, 21, 13, 10),
      );
      final restored = GameScoreRecord.fromJson(record.toJson());
      expect(restored.mode, GameModeKind.typeMatcher);
      expect(restored.score, 80);
      expect(restored.xpEarned, 70);
    });
  });

  group('Pronoun curriculum data', () {
    test('includes 8 distinct pronoun types with 4 questions each (32 total)',
        () {
      expect(kPronounTopics.length, 8);
      final ids = kPronounTopics.map((t) => t.id).toSet();
      expect(ids.length, 8);
      var totalQuestions = 0;
      for (final topic in kPronounTopics) {
        expect(topic.explanation, isNotEmpty);
        expect(topic.commonPronouns, isNotEmpty);
        expect(topic.keyRules, isNotEmpty);
        expect(topic.examples, isNotEmpty);
        expect(topic.questions.length, 4);
        totalQuestions += topic.questions.length;
      }
      expect(totalQuestions, 32);
    });

    test('buildMixedQuizTopic selects balanced unique questions across types',
        () {
      final mixed = buildMixedQuizTopic(questionCount: 8, seed: 42);
      expect(mixed.id, 'mixed');
      expect(mixed.questions.length, 8);
      expect(mixed.questions.map((q) => q.id).toSet().length, 8);
      expect(mixed.questions.map((q) => q.topicId).toSet().length, 8);
    });
    test('includes 7 daily practice sets with 21 varied exercises', () {
      expect(kDailyPracticeSets.length, 7);
      var totalExercises = 0;
      for (final set in kDailyPracticeSets) {
        expect(set.exercises.length, 3);
        expect(
          set.exercises.map((e) => e.kind).toSet(),
          {
            DailyExerciseKind.fixSentence,
            DailyExerciseKind.chooseInContext,
            DailyExerciseKind.communicationPrompt,
          },
        );
        for (final ex in set.exercises) {
          expect(ex.explanation, isNotEmpty);
          expect(ex.communicationTip, isNotEmpty);
          if (ex.isMultipleChoice) {
            expect(ex.options.length, greaterThanOrEqualTo(3));
          } else {
            expect(ex.targetPronouns, isNotEmpty);
            expect(ex.sampleAnswer, isNotEmpty);
          }
          totalExercises++;
        }
      }
      expect(totalExercises, 21);
    });

    test('provides valid activity pools for all 3 Pronoun Arcade mini-games',
        () {
      expect(kTypeMatcherRounds.length, 12);
      expect(kFixItFastRounds.length, 12);
      expect(kWordHuntRounds.length, 8);

      for (final round in kTypeMatcherRounds) {
        expect(round.highlightedWord, isNotNull);
        expect(round.correctIndex, inInclusiveRange(0, round.options.length - 1));
      }
      for (final round in kFixItFastRounds) {
        expect(round.correctIndex, inInclusiveRange(0, round.options.length - 1));
      }
      for (final puzzle in kWordHuntRounds) {
        expect(puzzle.pronounIndices, isNotEmpty);
        for (final idx in puzzle.pronounIndices) {
          expect(idx, inInclusiveRange(0, puzzle.tokens.length - 1));
        }
      }
    });

    test('includes 7 colorful beginner tutorial slides and 3 warm-up questions',
        () {
      expect(kBeginnerTutorialSlides.length, 7);
      for (final slide in kBeginnerTutorialSlides) {
        expect(slide.title, isNotEmpty);
        expect(slide.explanation, isNotEmpty);
        expect(slide.quickTip, isNotEmpty);
        expect(slide.examples, isNotEmpty);
      }
      expect(kTutorialWarmupQuestions.length, 3);
      for (final q in kTutorialWarmupQuestions) {
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
      }
    });

    test('includes 6 everyday conversation lessons with reply challenges', () {
      expect(kConversationLessons.length, 6);
      final ids = kConversationLessons.map((l) => l.id).toSet();
      expect(ids.length, 6);
      for (final lesson in kConversationLessons) {
        expect(lesson.lines.length, greaterThanOrEqualTo(4));
        expect(lesson.pronounTypes, isNotEmpty);
        expect(lesson.naturalTip, isNotEmpty);
        expect(
          lesson.replyChallenge.correctIndex,
          inInclusiveRange(0, lesson.replyChallenge.options.length - 1),
        );
      }
    });

    test('includes 12 valid sentence correction items with clean fixes', () {
      expect(kSentenceCorrectionItems.length, 12);
      final ids = kSentenceCorrectionItems.map((i) => i.id).toSet();
      expect(ids.length, 12);
      for (final item in kSentenceCorrectionItems) {
        expect(item.mistakeIndex, inInclusiveRange(0, item.tokens.length - 1));
        expect(
          item.correctOptionIndex,
          inInclusiveRange(0, item.options.length - 1),
        );
        expect(
          item.correctedSentence,
          isNot(equals(item.originalSentence)),
        );
        expect(item.explanation, isNotEmpty);
      }
    });
  });

  group('AppState', () {
    test('filters topics by search query and category', () async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      state.setSearchQuery('mine');
      expect(state.filteredTopics.map((t) => t.id), ['possessive']);

      state.clearFilters();
      state.setCategoryFilter(PronounCategory.special);
      expect(
        state.filteredTopics.map((t) => t.id).toList(),
        ['indefinite', 'reciprocal'],
      );
    });

    test('records attempts, detects pronouns, and updates mastery', () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      final detected = state.detectPronounsInText(
        'reciprocal',
        'Both friends helped each other during finals.',
      );
      expect(detected, contains('each other'));

      final now = DateTime.now();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'q1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: now,
        ),
      );

      expect(state.attempts.length, 1);
      expect(state.masteryForTopic('personal'), 1.0);
      expect(state.isTopicMastered('personal'), isTrue);
      expect(state.topicsMasteredCount, 1);
      expect(state.averageQuizAccuracy, 100);
      expect(state.practiceStreakDays, 1);

      await state.clearAllProgress();
      expect(state.attempts, isEmpty);
      expect(state.topicsMasteredCount, 0);
    });

    test('tracks daily exercise completions and updates streak', () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      final set = kDailyPracticeSets.first;
      final dayKey = state.todayDayKey;
      expect(state.completedCountForSet(dayKey, set), 0);
      expect(state.isDailySetComplete(dayKey, set), isFalse);

      for (final ex in set.exercises) {
        await state.completeDailyExercise(
          ex,
          dayKey: dayKey,
          isCorrect: true,
          responseNote: ex.isMultipleChoice ? '' : ex.sampleAnswer,
        );
      }

      expect(state.completedCountForSet(dayKey, set), 3);
      expect(state.isDailySetComplete(dayKey, set), isTrue);
      expect(state.practiceStreakDays, 1);
      expect(
        state.attempts.every((a) => a.mode == PracticeMode.dailyExercise),
        isTrue,
      );

      await state.clearAllProgress();
      expect(state.completedCountForSet(dayKey, set), 0);
    });

    test('records game scores, detects new high scores, and levels up XP',
        () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      expect(state.playerLevel, 1);
      final firstRun = GameScoreRecord(
        id: 'g1',
        mode: GameModeKind.typeMatcher,
        score: 90,
        bestCombo: 5,
        accuracyPercent: 100,
        roundsPlayed: 6,
        playedAt: DateTime.now(),
      );
      final isFirstBest = await state.recordGameScore(firstRun);
      expect(isFirstBest, isTrue);
      expect(state.highScoreForGame(GameModeKind.typeMatcher), 90);
      expect(state.totalGameXp, firstRun.xpEarned);
      expect(state.attempts.first.mode, PracticeMode.game);

      final secondRun = GameScoreRecord(
        id: 'g2',
        mode: GameModeKind.typeMatcher,
        score: 120,
        bestCombo: 6,
        accuracyPercent: 100,
        roundsPlayed: 6,
        playedAt: DateTime.now(),
      );
      final isSecondBest = await state.recordGameScore(secondRun);
      expect(isSecondBest, isTrue);
      expect(state.highScoreForGame(GameModeKind.typeMatcher), 120);
      expect(state.playerLevel, greaterThanOrEqualTo(2));
      expect(state.topGameScores.first.score, 120);

      await state.clearAllProgress();
      expect(state.gameScores, isEmpty);
      expect(state.totalGameXp, 0);
    });

    test('persists beginner tutorial completion in AppSettings', () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      expect(state.settings.hasCompletedTutorial, isFalse);
      await state.markTutorialCompleted();
      expect(state.settings.hasCompletedTutorial, isTrue);
      expect((await storage.loadSettings()).hasCompletedTutorial, isTrue);
    });

    test('tracks completed everyday conversations and clears them on reset',
        () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      final cafe = kConversationLessons.first;
      expect(state.completedConversationsCount, 0);
      expect(state.isConversationCompleted(cafe.id), isFalse);

      await state.completeConversation(cafe, isCorrect: true);
      expect(state.completedConversationsCount, 1);
      expect(state.isConversationCompleted(cafe.id), isTrue);
      expect(state.attempts.first.mode, PracticeMode.conversation);

      await state.clearAllProgress();
      expect(state.completedConversationsCount, 0);
      expect(await storage.loadCompletedConversations(), isEmpty);
    });

    test(
        'computes weekly activity, overall progress, and achievement unlocks',
        () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      expect(state.unlockedAchievementsCount, 0);
      expect(state.overallLearningScore, 0);
      expect(state.weeklyActivityCounts.length, 7);

      await state.markTutorialCompleted();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'quiz-badge-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );
      await state.completeConversation(kConversationLessons.first, isCorrect: true);

      // Should unlock: First Steps, Visual Starter, Quiz Whiz (3 badges).
      expect(state.weeklyActivityCounts.last, 2);
      expect(state.totalAttemptsThisWeek, 2);
      expect(state.overallLearningScore, greaterThan(0));
      expect(state.unlockedAchievementsCount, 3);
      expect(
        state.achievements.where((b) => b.isUnlocked).map((b) => b.id).toSet(),
        {'first-steps', 'visual-starter', 'quiz-whiz'},
      );
    });

    test('prioritizes weak pronoun topics in personalized recommendations',
        () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      // New learner gets tutorial recommendation first.
      expect(
        state.recommendations.first.actionKind,
        RecommendationActionKind.tutorial,
      );

      // Simulate struggling on Reflexive Pronouns (1/4 = 25%).
      await state.markTutorialCompleted();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'weak-ref',
          topicId: 'reflexive',
          topicTitle: 'Reflexive Pronouns',
          mode: PracticeMode.quiz,
          score: 1,
          totalQuestions: 4,
          confidenceRating: 2,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      final insight = state.learnerInsight;
      expect(insight.readinessLabel, 'Targeted Practice');
      expect(insight.focusTopics, contains('Reflexive Pronouns'));

      final topRec = state.recommendations.first;
      expect(topRec.priority, RecommendationPriority.high);
      expect(topRec.topicId, 'reflexive');
      expect(topRec.actionKind, RecommendationActionKind.topicLesson);
    });
  });

  group('Proniva widget flows', () {
    testWidgets('navigates across bottom tabs and opens a pronoun lesson',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      expect(find.text('Proniva'), findsOneWidget);
      expect(find.text('Welcome to Proniva'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Pronoun of the Day'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pronoun of the Day'), findsOneWidget);

      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Personal Pronouns'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Personal Pronouns'), findsOneWidget);
      await tester.tap(find.text('Personal Pronouns'));
      await tester.pumpAndSettle();

      expect(find.text('Common Words'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Everyday Examples'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Everyday Examples'), findsOneWidget);
    });

    testWidgets('completes a guided practice sentence and shows it in Progress',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Record Practice'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -140));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Record Practice'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'Maya and I finished the project together.',
      );
      await tester.pump();
      expect(find.textContaining('Detected:'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Save Practice Session'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Practice Session'));
      await tester.pumpAndSettle();
      expect(find.text('Practice Saved!'), findsOneWidget);

      await tester.tap(find.text('View Progress'));
      await tester.pumpAndSettle();
      expect(find.text('Your Progress'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('"Maya and I finished the project together."'),
        250,
        scrollable: find.descendant(
          of: find.byType(ProgressScreen),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(
        find.text('"Maya and I finished the project together."'),
        findsOneWidget,
      );
    });

    testWidgets(
        'runs topic quiz with hint, instant feedback, and answer review',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Start Topic Quiz'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -140));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start Topic Quiz'));
      await tester.pumpAndSettle();

      // Hint toggle reveals a quick rule before answering.
      expect(find.text('Question 1 of 4'), findsOneWidget);
      await tester.tap(find.text('Hint'));
      await tester.pumpAndSettle();
      expect(find.text('Hide hint'), findsOneWidget);

      // Q1: correct answer is "I" -> instant feedback appears immediately.
      await tester.tap(find.text('I'));
      await tester.pumpAndSettle();
      expect(find.text('Nice work!'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Next Question'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Q2: intentionally pick a wrong answer to verify corrective feedback.
      await tester.tap(find.text('we'));
      await tester.pumpAndSettle();
      expect(find.text('Good try — here is why:'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Next Question'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Q3: correct answer is "it".
      await tester.tap(find.text('it'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Next Question'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Q4: correct answer is "me".
      await tester.tap(find.text('me'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Finish & See Review'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Finish & See Review'));
      await tester.pumpAndSettle();

      expect(find.text('Quiz Complete!'), findsOneWidget);
      expect(find.text('3/4'), findsOneWidget);
      expect(find.text('Retry Missed (1)'), findsOneWidget);
      expect(find.text('Answer Review'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.score, 3);
    });

    testWidgets(
        'opens Daily Practice from Home and completes a Grammar Fix exercise',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text("Today's Daily Practice"),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text("Today's Daily Practice"));
      await tester.pumpAndSettle();

      expect(find.text('Daily Practice'), findsOneWidget);
      expect(find.text('0/3 done'), findsOneWidget);

      final todayFirst = state.todaysDailySet.exercises.first;
      final correctOption = todayFirst.options[todayFirst.correctIndex];
      await tester.scrollUntilVisible(
        find.text(correctOption),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(correctOption));
      await tester.pumpAndSettle();
      await tester.tap(find.text(correctOption));
      await tester.pumpAndSettle();

      expect(find.text('Spot on!'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('1/3 done'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1/3 done'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.mode, PracticeMode.dailyExercise);
    });

    testWidgets('plays a Word Hunt mini-game round and updates live score',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      final expectedFirst = buildWordHuntRounds(count: 5, seed: 7).first;

      await tester.pumpWidget(
        MaterialApp(
          home: GamePlayScreen(
            appState: state,
            mode: GameModeKind.wordHunt,
            seed: 7,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0 pts'), findsOneWidget);
      for (final idx in expectedFirst.pronounIndices) {
        await tester.tap(find.text(expectedFirst.tokens[idx]));
        await tester.pump();
      }

      await tester.tap(
        find.text('Check Words (${expectedFirst.pronounIndices.length} selected)'),
      );
      await tester.pumpAndSettle();

      final expectedPts = expectedFirst.pronounIndices.length * 10;
      expect(find.text('$expectedPts pts'), findsOneWidget);
      expect(find.text('Found them all! +$expectedPts pts'), findsOneWidget);
    });

    testWidgets(
        'walks through Beginner Tutorial slides and completes warm-up check',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: BeginnerTutorialScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What Is a Pronoun?'), findsOneWidget);
      expect(find.text('Maya'), findsOneWidget);
      expect(find.text('she'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Why Do We Use Them?'), findsOneWidget);
      expect(find.text('WITHOUT PRONOUNS'), findsOneWidget);
      expect(find.text('WITH PRONOUNS'), findsOneWidget);

      await tester.tap(find.text('Try Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Mini Warm-Up Check'), findsOneWidget);

      await tester.tap(find.text('it'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('This'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('This'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('mine').last,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('mine').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('mine').last);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Tutorial Complete! (3/3)'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Tutorial Complete! (3/3)'), findsOneWidget);
      expect(state.settings.hasCompletedTutorial, isTrue);
    });

    testWidgets(
        'steps through an everyday conversation and answers Your Turn to Reply',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      final cafe = kConversationLessons.first;

      await tester.pumpWidget(
        MaterialApp(
          home: ConversationDetailScreen(
            appState: state,
            lesson: cafe,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ordering at a Cafe'), findsOneWidget);
      await tester.tap(find.text('Step by Step'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Next Line (1/'), findsOneWidget);

      await tester.tap(find.text('Full Dialogue'));
      await tester.pumpAndSettle();

      final correctReply =
          cafe.replyChallenge.options[cafe.replyChallenge.correctIndex];
      await tester.scrollUntilVisible(
        find.text(correctReply),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -140));
      await tester.pumpAndSettle();
      await tester.tap(find.text(correctReply));
      await tester.pumpAndSettle();

      expect(find.text('Sounds very natural!'), findsOneWidget);
      expect(state.isConversationCompleted(cafe.id), isTrue);
    });

    testWidgets(
        'renders Progress Dashboard with chart, achievements, and history filter',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.markTutorialCompleted();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'q-dash-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns Quiz',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );
      await state.completeConversation(
        kConversationLessons.first,
        isCorrect: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProgressScreen(appState: state),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Dashboard'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Last 7 Days'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Last 7 Days'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Learning Milestones'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Learning Milestones'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Achievements'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('3 of 8 unlocked'), findsOneWidget);
      expect(find.text('First Steps'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Saved History'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Dialogues'));
      await tester.pumpAndSettle();
      expect(find.text('Dialogue: Ordering at a Cafe'), findsOneWidget);
      expect(find.text('Personal Pronouns Quiz'), findsNothing);
    });

    testWidgets(
        'shows Personalized Study Plan tailored to weak and strong topics',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.markTutorialCompleted();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'plan-weak',
          topicId: 'reflexive',
          topicTitle: 'Reflexive Pronouns',
          mode: PracticeMode.quiz,
          score: 2,
          totalQuestions: 4,
          confidenceRating: 3,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );
      await state.recordAttempt(
        PracticeAttempt(
          id: 'plan-strong',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecommendationsScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your Study Plan'), findsOneWidget);
      expect(find.text('Targeted Practice'), findsOneWidget);
      expect(find.text('Focus Areas to Strengthen'), findsOneWidget);
      expect(find.text('Your Strengths'), findsOneWidget);
      expect(find.text('Retry Reflexive Pronouns Quiz'), findsOneWidget);
    });

    testWidgets(
        'identifies a pronoun mistake and corrects it in Sentence Correction',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      final item = kSentenceCorrectionItems.first; // "Me and Sara walked to the library."

      await tester.pumpWidget(
        MaterialApp(
          home: SentenceCorrectionScreen(
            appState: state,
            customItems: [item],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Step 1: Tap the pronoun mistake in this sentence'),
        findsOneWidget,
      );

      // Tap wrong word first to verify gentle coaching.
      await tester.tap(find.text('Sara'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Not that word — look closely at the pronouns in the sentence!',
        ),
        findsOneWidget,
      );

      // Tap the actual pronoun mistake ("Me").
      await tester.tap(find.text('Me'));
      await tester.pumpAndSettle();
      expect(
        find.text('Great catch! Now pick the correct word:'),
        findsOneWidget,
      );

      // Choose the right replacement ("I").
      await tester.tap(find.text('I'));
      await tester.pumpAndSettle();
      expect(find.text('Corrected cleanly!'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Finish & Review Fixes'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Finish & Review Fixes'));
      await tester.pumpAndSettle();

      expect(find.text('Corrections Complete!'), findsOneWidget);
      expect(find.text('Before & After Review'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.mode, PracticeMode.sentenceCorrection);
      expect(state.attempts.first.score, 1);
    });

    testWidgets(
        'renders modern homepage with welcome section, learning options, and navigation bar',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      // Welcome section
      expect(find.text('Welcome to Proniva'), findsOneWidget);
      expect(
        find.text('Master pronouns in everyday communication'),
        findsOneWidget,
      );
      expect(find.text('Start Learning'), findsOneWidget);
      expect(find.text('Daily Practice'), findsOneWidget);

      // Navigation bar
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('Practice'), findsOneWidget);
      expect(find.text('Progress'), findsOneWidget);

      // Tapping Start Learning switches to the Learn tab
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();
      expect(find.text('Learn Pronouns'), findsOneWidget);

      // Switch back to Home and verify Learning Options section
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Pronoun Lessons'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Learning Options'), findsOneWidget);
      expect(find.text('Pronoun Lessons'), findsOneWidget);
      expect(find.text('Study Plan'), findsOneWidget);
    });
  });

  group('Authentication security & flows', () {
    test('AuthSecurity hashes with unique salts, verifies, and validates forms',
        () {
      final salt1 = AuthSecurity.generateSalt();
      final salt2 = AuthSecurity.generateSalt();
      expect(salt1, isNot(equals(salt2)));

      final hash = AuthSecurity.hashPassword('SecurePass1!', salt1);
      expect(AuthSecurity.verifyPassword('SecurePass1!', salt1, hash), isTrue);
      expect(AuthSecurity.verifyPassword('WrongPass1!', salt1, hash), isFalse);

      expect(AuthSecurity.validateFullName('A'), isNotNull);
      expect(AuthSecurity.validateFullName('Alex Morgan'), isNull);
      expect(AuthSecurity.validateEmail('bad-email'), isNotNull);
      expect(AuthSecurity.validateEmail('alex@example.com'), isNull);
      expect(AuthSecurity.validateRegistrationPassword('weak'), isNotNull);
      expect(
        AuthSecurity.validateRegistrationPassword('StrongPass1'),
        isNull,
      );
      expect(
        AuthSecurity.evaluateStrength('StrongPass1!'),
        PasswordStrength.strong,
      );
    });

    test('AppState registers, logs in, enforces 5-attempt lockout, and logs out',
        () async {
      final storage = InMemoryStorageService();
      final state = AppState(storageService: storage);
      await state.initialize();

      final reg = await state.registerUser(
        fullName: 'Alex Morgan',
        email: 'Alex@Example.com',
        password: 'Password123',
      );
      expect(reg.success, isTrue);
      expect(state.currentUser?.email, 'alex@example.com');

      // Duplicate email rejected.
      final dup = await state.registerUser(
        fullName: 'Alex Two',
        email: 'alex@example.com',
        password: 'Password123',
      );
      expect(dup.success, isFalse);

      await state.logout();
      expect(state.currentUser, isNull);

      // 5 consecutive wrong attempts trigger temporary lockout.
      for (var i = 0; i < 5; i++) {
        final fail = await state.loginUser(
          email: 'alex@example.com',
          password: 'WrongPassword1',
        );
        expect(fail.success, isFalse);
      }
      expect(state.isLoginLocked, isTrue);
    });

    testWidgets(
        'LoginScreen and RegisterScreen validate inputs and sign user into Proniva',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state));
      await tester.pumpAndSettle();

      // Starts on LoginScreen.
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsWidgets);

      // Empty submit shows validation errors.
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);

      // Navigate to RegisterScreen.
      await tester.scrollUntilVisible(
        find.text('Create an Account'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Create an Account'));
      await tester.pumpAndSettle();
      expect(find.text('Join Proniva'), findsOneWidget);

      // Fill registration form and verify live strength meter.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Alex Morgan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'alex@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'StrongPass1!',
      );
      await tester.pump();
      expect(find.text('Strong'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'StrongPass1!',
      );
      await tester.scrollUntilVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      // Lands on Proniva homepage after registration.
      expect(find.text('Welcome to Proniva'), findsOneWidget);
      expect(state.currentUser?.fullName, 'Alex Morgan');
    });

    testWidgets(
        'LoginScreen allows any valid email to log in without prior registration',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'any.learner@customdomain.org',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'MyPass1234',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Proniva'), findsOneWidget);
      expect(state.currentUser?.email, 'any.learner@customdomain.org');
      expect(state.currentUser?.fullName, 'Any Learner');
    });
  });

  group('Pronoun Learning Module', () {
    test('provides 8 learning module units with definitions, explanations, and examples',
        () {
      expect(kLearningModuleUnits.length, 8);
      for (final unit in kLearningModuleUnits) {
        expect(unit.definition, isNotEmpty);
        expect(unit.simpleExplanation, isNotEmpty);
        expect(unit.keyPronouns, isNotEmpty);
        expect(unit.examples.length, greaterThanOrEqualTo(2));
      }
    });

    testWidgets(
        'renders overview, filters units, and shows definitions and real-life examples',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: PronounLearningModuleScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pronoun Learning Module'), findsOneWidget);
      expect(find.text('What Is a Pronoun?'), findsOneWidget);
      expect(find.text('All 8 Types'), findsOneWidget);

      // Filter to Possessive Pronouns
      await tester.tap(find.text('Possessive'));
      await tester.pumpAndSettle();

      expect(find.text('Possessive Pronouns'), findsOneWidget);
      expect(find.text('Definition'), findsOneWidget);
      expect(find.text('Simple Explanation'), findsOneWidget);
      expect(find.text('Real-Life Examples'), findsOneWidget);
      expect(find.text('At a Café'), findsOneWidget);
    });

    testWidgets(
        'renders 5 separate pronoun learning cards with distinct badges',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                PersonalPronounLearningCard(onTap: () {}),
                PossessivePronounLearningCard(onTap: () {}),
                ReflexivePronounLearningCard(onTap: () {}),
                DemonstrativePronounLearningCard(onTap: () {}),
                RelativePronounLearningCard(onTap: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Subject & Object'), findsOneWidget);
      expect(find.text('Ownership · No Apostrophe'), findsOneWidget);
      expect(find.text('-self / -selves'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Clause Connectors'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Near vs Far'), findsOneWidget);
      expect(find.text('Clause Connectors'), findsOneWidget);
    });

    testWidgets(
        'PersonalPronounLessonScreen shows subject/object guide, examples, and interactive practice',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: PersonalPronounLessonScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Personal Pronoun Lessons'), findsOneWidget);
      expect(find.text('Subject & Object Pronouns'), findsOneWidget);
      expect(find.text('Subject vs Object Guide'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Practice Questions'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Practice Questions'), findsOneWidget);

      // Answer first question ("I")
      final q1Choice = find.widgetWithText(
        ChoiceChip,
        kPersonalPronounQuestions.first.options[1],
      ).first;
      await tester.scrollUntilVisible(
        q1Choice,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(q1Choice);
      await tester.pumpAndSettle();

      expect(find.textContaining('Correct!'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('1/5 answered · 1 correct'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1/5 answered · 1 correct'), findsOneWidget);
    });

    testWidgets(
        'PossessivePronounLessonScreen renders explanation, guide, examples, and interactive activities',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: PossessivePronounLessonScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Possessive Pronoun Lessons'), findsOneWidget);
      expect(find.text('Determiner vs Pronoun Guide'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Activity 1: Choose the Pronoun'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Activity 1: Choose the Pronoun'), findsOneWidget);

      final q1Choice = find.widgetWithText(
        ChoiceChip,
        kPossessiveQuestions.first.options[1],
      ).first;
      await tester.scrollUntilVisible(
        q1Choice,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(q1Choice);
      await tester.pumpAndSettle();
      expect(find.textContaining('Correct!'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Activity 2: Fix the Apostrophe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Activity 2: Fix the Apostrophe'), findsOneWidget);

      final fixChoice = find.widgetWithText(
        ChoiceChip,
        kPossessiveFixItems.first.options[1],
      ).last;
      await tester.scrollUntilVisible(
        fixChoice,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(fixChoice);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Clean fix!'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Clean fix!'), findsOneWidget);
    });

    testWidgets(
        'InteractiveQuizScreen shows 4 options, automatic scoring, and instant feedback',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      final topic = PronounTopic(
        id: 'test-quiz',
        title: 'Test Pronoun Quiz',
        subtitle: '2 questions',
        category: PronounCategory.core,
        explanation: 'Test',
        commonPronouns: const ['I', 'me'],
        keyRules: const ['Rule'],
        commonMistake: 'Mistake',
        guidedPrompt: 'Prompt',
        examples: const [],
        questions: [
          kPronounTopics.first.questions[0],
          kPronounTopics.first.questions[1],
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: InteractiveQuizScreen(
            appState: state,
            topic: topic,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 2'), findsOneWidget);
      expect(find.text('Score: 0/2'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);

      // Tap correct answer for Q1
      final q1Correct =
          topic.questions[0].options[topic.questions[0].correctIndex];
      await tester.tap(find.text(q1Correct));
      await tester.pumpAndSettle();

      expect(find.text('Score: 1/2'), findsOneWidget);
      expect(find.text('Correct! +1 point'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Next Question'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Next Question'));
      await tester.pumpAndSettle();

      // Tap wrong answer for Q2
      final q2WrongIndex = topic.questions[1].correctIndex == 0 ? 1 : 0;
      await tester.tap(find.text(topic.questions[1].options[q2WrongIndex]));
      await tester.pumpAndSettle();

      expect(find.text('Not quite right'), findsOneWidget);
      expect(find.text('Score: 1/2'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('See Final Score'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('See Final Score'));
      await tester.pumpAndSettle();

      expect(find.text('Quiz Complete!'), findsOneWidget);
      expect(find.text('Score: 1 / 2 (50%)'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.score, 1);
    });

    testWidgets(
        'FillInBlankScreen fills blanks via word bank, validates answer, and records score',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: FillInBlankScreen(
            appState: state,
            items: kFillInBlankItems.take(2).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fill in the Blank'), findsOneWidget);
      expect(find.text('Sentence 1 of 2'), findsOneWidget);
      expect(find.text('Score: 0/2'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'I'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Check Answer'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Check Answer'));
      await tester.pumpAndSettle();

      expect(find.text('Spot on! "I"'), findsOneWidget);
      expect(find.text('Score: 1/2'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Next Sentence'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Next Sentence'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'me'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Check Answer'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Check Answer'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Finish Exercise'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Finish Exercise'));
      await tester.pumpAndSettle();

      expect(find.text('Exercise Complete!'), findsOneWidget);
      expect(find.text('Score: 2 / 2 (100%)'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.score, 2);
    });

    testWidgets(
        'DailyPracticeScreen displays learning goals and interactive daily challenges',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: DailyPracticeScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Daily Learning Goals'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Daily Learning Goals'), findsOneWidget);
      expect(find.text('0/3'), findsOneWidget);

      await tester.tap(find.text('Goal: 6 (with Challenges)'));
      await tester.pumpAndSettle();
      expect(find.text('0/6'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Daily Challenges'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Daily Challenges'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text(kDailyChallengeQuestions.first.options[1]).first);
      await tester.pumpAndSettle();

      expect(find.text('Challenge cleared!'), findsOneWidget);
    });

    testWidgets(
        'SituationConversationsScreen filters School, Home, Workplace, and Social dialogues',
        (tester) async {
      expect(kSituationConversations.length, 4);

      await tester.pumpWidget(
        const MaterialApp(
          home: SituationConversationsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Real-Life Conversations'), findsOneWidget);
      expect(find.text('All Situations'), findsOneWidget);
      expect(find.text('School'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Workplace'), findsOneWidget);
      expect(find.text('Social'), findsOneWidget);

      await tester.tap(find.text('Workplace'));
      await tester.pumpAndSettle();

      expect(find.text('Client Call Follow-Up'), findsOneWidget);
      expect(find.text('Group Science Project'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Please send them to Priya or me.'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Please send them to Priya or me.'));
      await tester.pumpAndSettle();
      expect(find.text('Natural reply!'), findsOneWidget);
    });

    testWidgets(
        'BeginnerModeScreen renders simple grammar lessons, easy examples, and quick check',
        (tester) async {
      expect(kBeginnerLessons.length, 4);
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: BeginnerModeScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Beginner Learning Mode'), findsOneWidget);
      expect(find.text('Pronouns Made Simple'), findsOneWidget);
      expect(find.text('Replacing Names (Doers)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Quick Beginner Check'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Quick Beginner Check'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text(kBeginnerQuickChecks.first.options[0]));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Awesome!'));
      expect(find.text('Awesome!'), findsOneWidget);
    });

    testWidgets(
        'AdvancedModeScreen renders complex sentences, challenging exercises, and grammar activity',
        (tester) async {
      expect(kAdvancedLessons.length, 4);
      expect(kAdvancedExercises.length, 3);
      expect(kAdvancedGrammarActivities.length, 2);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdvancedModeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Advanced Learning Mode'), findsOneWidget);
      expect(find.text('Complex Sentence Breakdowns'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Challenging Exercises'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Challenging Exercises'), findsOneWidget);

      final ex1Choice = find.widgetWithText(
        ChoiceChip,
        kAdvancedExercises.first.options[1],
      );
      await tester.scrollUntilVisible(
        ex1Choice,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(ex1Choice);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sharp grammar!'));
      expect(find.text('Sharp grammar!'), findsOneWidget);
    });

    testWidgets(
        'ProgressScreen renders personalized dashboard with completed lessons, quiz scores, achievements, and learning progress',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.registerUser(
        fullName: 'Alex Morgan',
        email: 'alex@example.com',
        password: 'Password123',
      );
      await state.recordAttempt(
        PracticeAttempt(
          id: 'dash-quiz-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProgressScreen(appState: state),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Alex Morgan's Dashboard"), findsOneWidget);
      expect(find.text('100%'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Completed Lessons'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Completed Lessons'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Quiz Scores'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Quiz Scores'), findsOneWidget);
      expect(find.text('4/4 (100%)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Achievements'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Achievements'), findsOneWidget);
    });

    testWidgets(
        'PerformanceReportScreen displays visual charts and activity breakdown report',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'rep-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 3,
          totalQuestions: 4,
          confidenceRating: 4,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PerformanceReportScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Performance Report'), findsOneWidget);
      expect(find.text('Performance Summary'), findsOneWidget);
      expect(find.text('Last 7 Days'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Pronoun Mastery Chart'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Pronoun Mastery Chart'), findsOneWidget);
      expect(find.text('75%'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Activity Breakdown'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Activity Breakdown'), findsOneWidget);
      expect(find.text('75% avg'), findsOneWidget);
    });

    testWidgets(
        'GamificationHubScreen displays points, learning streak, badges, and unlockable rewards',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'gam-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      final pts = GamificationCalculator.totalPoints(
        gameXp: state.totalGameXp,
        attemptCount: state.attempts.length,
        conversationCount: state.completedConversationsCount,
        unlockedBadges: state.unlockedAchievementsCount,
      );
      expect(pts, greaterThanOrEqualTo(75));

      await tester.pumpWidget(
        MaterialApp(
          home: GamificationHubScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Points, Badges & Rewards'), findsOneWidget);
      expect(find.text('$pts pts'), findsOneWidget);
      expect(find.text('Learning Streak'), findsOneWidget);
      expect(find.text('Unlockable Rewards'), findsOneWidget);
      expect(find.text('First Steps Ribbon'), findsOneWidget);
      expect(find.text('Unlocked'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Achievement Badges'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Achievement Badges'), findsOneWidget);
    });

    testWidgets(
        'BookmarksScreen saves important lessons and shows difficult topics to revisit',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await state.toggleBookmark('personal');
      expect(state.isTopicBookmarked('personal'), isTrue);

      // Record a low-score attempt on reflexive so it appears under Difficult Topics
      await state.recordAttempt(
        PracticeAttempt(
          id: 'diff-1',
          topicId: 'reflexive',
          topicTitle: 'Reflexive Pronouns',
          mode: PracticeMode.quiz,
          score: 1,
          totalQuestions: 4,
          confidenceRating: 2,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BookmarksScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saved & Difficult Topics'), findsOneWidget);
      expect(find.text('Bookmarked Lessons'), findsOneWidget);
      expect(find.text('1 saved'), findsOneWidget);
      expect(find.text('Personal Pronouns'), findsOneWidget);
      expect(find.text('Difficult Topics to Revisit'), findsOneWidget);
      expect(find.text('Reflexive Pronouns'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove bookmark'));
      await tester.pumpAndSettle();
      expect(find.text('0 saved'), findsOneWidget);
    });

    testWidgets(
        'SearchScreen finds pronoun categories, grammar lessons, examples, and practice questions',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      // Unit check on PronounSearchService across all 4 result kinds
      final allResults = PronounSearchService.search(
        query: 'mine',
        topics: state.topics,
      );
      expect(
        allResults.map((r) => r.kind).toSet(),
        containsAll([
          SearchResultKind.category,
          SearchResultKind.lesson,
          SearchResultKind.example,
          SearchResultKind.question,
        ]),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SearchScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Search Proniva'), findsOneWidget);
      expect(find.text('Popular Searches'), findsOneWidget);

      await tester.tap(find.widgetWithText(ActionChip, 'mine'));
      await tester.pumpAndSettle();

      expect(find.text('Possessive Pronouns'), findsWidgets);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Questions'));
      await tester.pumpAndSettle();
      expect(find.text('Question'), findsWidgets);
    });

    testWidgets(
        'AppShell adapts navigation between mobile NavigationBar, tablet NavigationRail, and extended desktop NavigationRail',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Mobile width (400x800) -> NavigationBar
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // 2. Wide tablet width (960x800) -> compact NavigationRail
      tester.view.physicalSize = const Size(960, 800);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      final tabletRail =
          tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(tabletRail.extended, isFalse);

      // 3. Desktop width (1366x900) -> extended NavigationRail + ResponsivePageBody
      tester.view.physicalSize = const Size(1366, 900);
      await tester.pumpAndSettle();
      final desktopRail =
          tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(desktopRail.extended, isTrue);
      expect(find.byType(ResponsivePageBody), findsOneWidget);
    });

    testWidgets(
        'Accessibility features support keyboard navigation, high contrast, large text, and semantics',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(PronivaApp(appState: state, requireAuth: false));
      await tester.pumpAndSettle();

      // Keyboard shortcut Alt+2 switches to Learn tab
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.text('Learn Pronouns'), findsOneWidget);

      // Open Display & Accessibility sheet and toggle Large Text + High Contrast
      await tester.tap(find.byTooltip('Display & accessibility settings'));
      await tester.pumpAndSettle();

      expect(find.text('Large Text Mode'), findsOneWidget);
      expect(find.text('High Contrast Colors'), findsOneWidget);

      await tester.tap(find.text('High Contrast Colors'));
      await tester.pumpAndSettle();
      expect(state.settings.highContrastEnabled, isTrue);

      await tester.tap(find.text('Large Text Mode'));
      await tester.pumpAndSettle();
      expect(state.settings.largeTextEnabled, isTrue);
    });

    testWidgets(
        'PronunciationStudioScreen renders phonetic guides, audio triggers, and communication examples',
        (tester) async {
      expect(kPronunciationEntries.length, 6);
      expect(await PronunciationService.speak('they'), isTrue);
      expect(await PronunciationService.speak('   '), isFalse);

      await tester.pumpWidget(
        const MaterialApp(
          home: PronunciationStudioScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pronunciation & Audio Studio'), findsOneWidget);
      expect(find.text('Speak With Confidence'), findsOneWidget);
      expect(find.text('they / them'), findsOneWidget);
      expect(find.textContaining('/ðeɪ/ · /ðɛm/'), findsOneWidget);

      await tester.tap(find.text('Listen').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Speaking:'), findsOneWidget);
    });

    testWidgets(
        'RecommendationsScreen suggests review lessons for low quiz scores and next unstarted lessons',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();
      await state.recordAttempt(
        PracticeAttempt(
          id: 'rec-low-1',
          topicId: 'reflexive',
          topicTitle: 'Reflexive Pronouns',
          mode: PracticeMode.quiz,
          score: 1,
          totalQuestions: 4,
          confidenceRating: 2,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RecommendationsScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Suggested Lessons for You'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Suggested Lessons for You'), findsOneWidget);
      expect(find.text('Reflexive Pronouns'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Quiz mastery 25% · Review lesson & examples'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Quiz mastery 25% · Review lesson & examples'),
        findsOneWidget,
      );
      expect(find.text('Review'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Start').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Start'), findsWidgets);
    });

    testWidgets(
        'FinalAssessmentScreen covers all 8 pronoun types with automatic scoring and performance feedback',
        (tester) async {
      final state = AppState(storageService: InMemoryStorageService());
      await state.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: FinalAssessmentScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Final Assessment'), findsOneWidget);
      expect(find.text('Question 1 of 8'), findsOneWidget);

      // Answer all 8 questions (pick the correct answer on each)
      for (var i = 0; i < state.topics.length; i++) {
        final q = state.topics[i].questions.first;
        final correctText = q.options[q.correctIndex];
        await tester.scrollUntilVisible(
          find.text(correctText),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(correctText));
        await tester.pumpAndSettle();

        final nextLabel =
            i < state.topics.length - 1 ? 'Next Question' : 'Submit Final Assessment';
        await tester.scrollUntilVisible(
          find.text(nextLabel),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(nextLabel));
        await tester.pumpAndSettle();
      }

      expect(find.text('Final Assessment Results'), findsOneWidget);
      expect(find.text('Pronoun Master'), findsOneWidget);
      expect(find.text('Score: 8 / 8 (100%)'), findsOneWidget);
      expect(find.text('Performance Feedback by Pronoun Type'), findsOneWidget);
      expect(state.attempts.length, 1);
      expect(state.attempts.first.topicId, 'final-assessment');
      expect(state.attempts.first.score, 8);
    });

    test(
        'PronivaDatabaseService persists user accounts, learning progress, quiz scores, bookmarks, and achievements',
        () async {
      SharedPreferences.setMockInitialValues({});
      final db = PronivaDatabaseService();
      final state = AppState(storageService: db);
      await state.initialize();

      await state.registerUser(
        fullName: 'Alex Morgan',
        email: 'alex@example.com',
        password: 'Password123',
      );
      await state.toggleBookmark('personal');
      await state.recordAttempt(
        PracticeAttempt(
          id: 'db-quiz-1',
          topicId: 'personal',
          topicTitle: 'Personal Pronouns',
          mode: PracticeMode.quiz,
          score: 4,
          totalQuestions: 4,
          confidenceRating: 5,
          practiceNote: '',
          completedAt: DateTime.now(),
        ),
      );

      final summary = await db.getSummary();
      expect(summary.usersCount, 1);
      expect(summary.progressCount, 1);
      expect(summary.quizScoresCount, 1);
      expect(summary.bookmarksCount, 1);
      expect(summary.achievementsCount, greaterThanOrEqualTo(1));

      // Reload from a fresh AppState backed by the same database
      final reloaded = AppState(storageService: PronivaDatabaseService());
      await reloaded.initialize();
      expect(reloaded.currentUser?.email, 'alex@example.com');
      expect(reloaded.isTopicBookmarked('personal'), isTrue);
      expect(reloaded.attempts.length, 1);
    });
  });
}
