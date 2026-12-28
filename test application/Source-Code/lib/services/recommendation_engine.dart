import '../models/conversation_lesson.dart';
import '../models/game_score.dart';
import '../models/learning_recommendation.dart';
import '../models/practice_attempt.dart';
import '../models/pronoun_topic.dart';

/// Deterministic, offline-first recommendation engine that inspects learner
/// performance across quizzes, guided sessions, daily exercises, dialogues,
/// and arcade runs to suggest the highest-impact next pronoun exercises.
class RecommendationEngine {
  const RecommendationEngine._();

  /// Builds a diagnostic summary highlighting strengths and weak spots.
  static LearnerInsight buildInsight({
    required List<PronounTopic> topics,
    required List<PracticeAttempt> attempts,
    required bool tutorialCompleted,
    required int conversationsDone,
  }) {
    final stats = _computeTopicStats(topics, attempts);
    final weakTopics = <PronounTopic>[];
    final strongTopics = <PronounTopic>[];

    for (final topic in topics) {
      final stat = stats[topic.id]!;
      if (stat.attemptCount == 0) continue;
      if (stat.recentAccuracy < 0.75) {
        weakTopics.add(topic);
      } else if (stat.bestAccuracy >= 0.8) {
        strongTopics.add(topic);
      }
    }

    weakTopics.sort(
      (a, b) => stats[a.id]!.recentAccuracy.compareTo(
            stats[b.id]!.recentAccuracy,
          ),
    );

    final String readinessLabel;
    final String coachingMessage;

    if (attempts.isEmpty && !tutorialCompleted) {
      readinessLabel = 'Just Starting';
      coachingMessage =
          'Start with the short visual tutorial or a quick quiz so Proniva can tailor exercises to your strengths.';
    } else if (weakTopics.isNotEmpty) {
      final topWeak = weakTopics.first.title;
      final pct = (stats[weakTopics.first.id]!.recentAccuracy * 100).round();
      readinessLabel = 'Targeted Practice';
      coachingMessage =
          'Your recent accuracy on $topWeak is $pct%. A quick review and retry will give you the biggest boost today.';
    } else if (strongTopics.length >= 5) {
      readinessLabel = 'Pronoun Pro';
      coachingMessage =
          'You have mastered ${strongTopics.length} pronoun types! Keep skills sharp with mixed challenges and real-life dialogues.';
    } else if (strongTopics.isNotEmpty || conversationsDone > 0) {
      readinessLabel = 'Building Momentum';
      coachingMessage =
          'Strong work on ${strongTopics.isNotEmpty ? strongTopics.first.title : 'everyday dialogues'}! Explore one new pronoun type next.';
    } else {
      readinessLabel = 'Getting Comfortable';
      coachingMessage =
          'You are off to a good start. Complete a few short exercises to unlock personalized weak-spot coaching.';
    }

    return LearnerInsight(
      readinessLabel: readinessLabel,
      coachingMessage: coachingMessage,
      focusTopics: weakTopics.map((t) => t.title).toList(),
      strongTopics: strongTopics.map((t) => t.title).toList(),
      recommendedCount: weakTopics.isNotEmpty ? weakTopics.length : 1,
    );
  }

  /// Returns up to [maxItems] prioritized, non-duplicate pronoun exercises.
  static List<LearningRecommendation> generate({
    required List<PronounTopic> topics,
    required List<PracticeAttempt> attempts,
    required List<ConversationLesson> conversations,
    required Set<String> completedConversationIds,
    required bool tutorialCompleted,
    required int todayDailyDone,
    required int todayDailyTotal,
    required int bestGameScore,
    int maxItems = 6,
  }) {
    final recommendations = <LearningRecommendation>[];
    final addedIds = <String>{};
    final stats = _computeTopicStats(topics, attempts);

    void add(LearningRecommendation rec) {
      if (recommendations.length >= maxItems) return;
      if (addedIds.add(rec.id)) {
        recommendations.add(rec);
      }
    }

    // 1. Weak topics (highest impact): recent accuracy below 75%.
    final weakTopics = topics
        .where(
          (t) => stats[t.id]!.attemptCount > 0 && stats[t.id]!.recentAccuracy < 0.75,
        )
        .toList()
      ..sort(
        (a, b) => stats[a.id]!.recentAccuracy.compareTo(
              stats[b.id]!.recentAccuracy,
            ),
      );

    for (final topic in weakTopics.take(2)) {
      final stat = stats[topic.id]!;
      final pct = (stat.recentAccuracy * 100).round();
      if (pct < 50) {
        add(
          LearningRecommendation(
            id: 'lesson-${topic.id}',
            title: 'Review ${topic.title}',
            subtitle: 'Quick rules & everyday examples before retrying',
            reason:
                'Recent score was $pct% — refreshing the key rules first makes the next quiz much easier.',
            priority: RecommendationPriority.high,
            actionKind: RecommendationActionKind.topicLesson,
            estimatedMinutes: 3,
            topicId: topic.id,
          ),
        );
      } else {
        add(
          LearningRecommendation(
            id: 'quiz-${topic.id}',
            title: 'Retry ${topic.title} Quiz',
            subtitle: '${topic.questions.length} focused questions with hints',
            reason:
                'You scored $pct% recently — one more focused pass can push this topic into mastery.',
            priority: RecommendationPriority.high,
            actionKind: RecommendationActionKind.topicQuiz,
            estimatedMinutes: 2,
            topicId: topic.id,
          ),
        );
      }
    }

    // 2. Onboarding tutorial for beginners who haven't finished it yet.
    if (!tutorialCompleted) {
      add(
        const LearningRecommendation(
          id: 'tutorial-basics',
          title: 'Visual Pronoun Tutorial',
          subtitle: '7 colorful slides + easy warm-up check',
          reason:
              'Great foundation before tackling harder pronoun types and mixed quizzes.',
          priority: RecommendationPriority.medium,
          actionKind: RecommendationActionKind.tutorial,
          estimatedMinutes: 3,
        ),
      );
    }

    // 3. Today's Daily Practice if incomplete.
    if (todayDailyTotal > 0 && todayDailyDone < todayDailyTotal) {
      final remaining = todayDailyTotal - todayDailyDone;
      add(
        LearningRecommendation(
          id: 'daily-today',
          title: "Finish Today's Daily Plan",
          subtitle: '$remaining of $todayDailyTotal exercise${remaining == 1 ? '' : 's'} remaining',
          reason:
              'Short daily practice strengthens grammar accuracy and builds your streak.',
          priority: todayDailyDone > 0
              ? RecommendationPriority.high
              : RecommendationPriority.medium,
          actionKind: RecommendationActionKind.dailyPractice,
          estimatedMinutes: remaining,
        ),
      );
    }

    // 4. Unpracticed Everyday Conversation matching a weak topic if possible.
    final unpracticedConversations = conversations
        .where((c) => !completedConversationIds.contains(c.id))
        .toList();
    if (unpracticedConversations.isNotEmpty) {
      final weakKeywords = weakTopics
          .map((t) => t.title.split(' ').first.toLowerCase())
          .toSet();
      final matched = unpracticedConversations.firstWhere(
        (c) => c.pronounTypes.any(
          (type) => weakKeywords.contains(type.toLowerCase()),
        ),
        orElse: () => unpracticedConversations.first,
      );
      add(
        LearningRecommendation(
          id: 'conv-${matched.id}',
          title: matched.title,
          subtitle: 'Dialogue · ${matched.pronounTypes.join(' & ')}',
          reason: weakKeywords.isNotEmpty
              ? 'Practice ${matched.pronounTypes.join(' & ').toLowerCase()} pronouns inside a real conversation.'
              : 'Seeing pronouns in natural dialogues helps them click faster.',
          priority: RecommendationPriority.medium,
          actionKind: RecommendationActionKind.conversation,
          estimatedMinutes: 2,
          conversationId: matched.id,
        ),
      );
    }

    // 5. Guided writing practice for a topic with low quiz accuracy or first topic.
    if (weakTopics.isNotEmpty) {
      final target = weakTopics.first;
      add(
        LearningRecommendation(
          id: 'guided-${target.id}',
          title: 'Write with ${target.title}',
          subtitle: 'Create your own everyday sentence',
          reason:
              'Writing a sentence yourself helps lock ${target.title.toLowerCase()} into active memory.',
          priority: RecommendationPriority.medium,
          actionKind: RecommendationActionKind.guidedPractice,
          estimatedMinutes: 2,
          topicId: target.id,
        ),
      );
    }

    // 6. Next unstarted pronoun topic.
    final unstarted = topics.where((t) => stats[t.id]!.attemptCount == 0).toList();
    if (unstarted.isNotEmpty) {
      final nextTopic = unstarted.first;
      add(
        LearningRecommendation(
          id: 'explore-${nextTopic.id}',
          title: 'Learn ${nextTopic.title}',
          subtitle: nextTopic.subtitle,
          reason: 'You have not practiced this pronoun type yet — expand your toolkit!',
          priority: RecommendationPriority.explore,
          actionKind: RecommendationActionKind.topicLesson,
          estimatedMinutes: 3,
          topicId: nextTopic.id,
        ),
      );
    }

    // 7. Mixed quiz or Arcade game challenge to reinforce strong topics.
    add(
      LearningRecommendation(
        id: 'mixed-challenge',
        title: 'Mixed Pronoun Challenge',
        subtitle: '8 shuffled questions across all 8 types',
        reason: attempts.length >= 3
            ? 'Mixing topics tests real-world recall much better than single-topic drills.'
            : 'Quick way to discover which pronoun types need extra focus.',
        priority: RecommendationPriority.explore,
        actionKind: RecommendationActionKind.mixedQuiz,
        estimatedMinutes: 3,
      ),
    );

    if (recommendations.length < maxItems) {
      final gameMode = bestGameScore == 0
          ? GameModeKind.typeMatcher
          : GameModeKind.fixItFast;
      add(
        LearningRecommendation(
          id: 'game-${gameMode.name}',
          title: 'Play ${gameMode.title}',
          subtitle: gameMode.subtitle,
          reason: bestGameScore == 0
              ? 'Warm up with a quick mini-game and earn your first Arcade XP.'
              : 'Beat your personal best ($bestGameScore pts) with fast recall.',
          priority: RecommendationPriority.explore,
          actionKind: RecommendationActionKind.game,
          estimatedMinutes: 2,
          gameMode: gameMode,
        ),
      );
    }

    return recommendations;
  }

  static Map<String, _TopicStat> _computeTopicStats(
    List<PronounTopic> topics,
    List<PracticeAttempt> attempts,
  ) {
    final map = <String, _TopicStat>{};
    for (final topic in topics) {
      final relevant = attempts
          .where(
            (a) =>
                a.topicId == topic.id &&
                (a.mode == PracticeMode.quiz ||
                    a.mode == PracticeMode.dailyExercise),
          )
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

      if (relevant.isEmpty) {
        // Fall back to guided practice if that's the only record for this topic.
        final guided = attempts
            .where(
              (a) =>
                  a.topicId == topic.id &&
                  a.mode == PracticeMode.guidedPractice,
            )
            .toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

        if (guided.isEmpty) {
          map[topic.id] = const _TopicStat(
            attemptCount: 0,
            recentAccuracy: 0,
            bestAccuracy: 0,
          );
          continue;
        }
        final latest = guided.first.normalizedMastery;
        final best = guided
            .map((a) => a.normalizedMastery)
            .reduce((a, b) => a > b ? a : b);
        map[topic.id] = _TopicStat(
          attemptCount: guided.length,
          recentAccuracy: latest,
          bestAccuracy: best,
        );
        continue;
      }

      // Weight the last 3 quiz/daily attempts for responsive recommendations.
      final window = relevant.take(3).toList();
      final recentAvg = window.fold<double>(
            0.0,
            (sum, a) => sum + a.normalizedMastery,
          ) /
          window.length;
      final best = relevant
          .map((a) => a.normalizedMastery)
          .reduce((a, b) => a > b ? a : b);

      map[topic.id] = _TopicStat(
        attemptCount: relevant.length,
        recentAccuracy: recentAvg,
        bestAccuracy: best,
      );
    }
    return map;
  }
}

class _TopicStat {
  const _TopicStat({
    required this.attemptCount,
    required this.recentAccuracy,
    required this.bestAccuracy,
  });

  final int attemptCount;
  final double recentAccuracy;
  final double bestAccuracy;
}
