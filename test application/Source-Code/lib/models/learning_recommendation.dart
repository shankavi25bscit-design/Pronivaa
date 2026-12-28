import 'game_score.dart';

/// Priority tier used to sort and style personalized recommendations.
enum RecommendationPriority {
  high('Focus Area'),
  medium('Next Step'),
  explore('Challenge');

  const RecommendationPriority(this.label);

  final String label;
}

/// Target destination launched when a learner taps a recommendation card.
enum RecommendationActionKind {
  tutorial,
  topicLesson,
  topicQuiz,
  guidedPractice,
  dailyPractice,
  conversation,
  mixedQuiz,
  game,
}

/// A single tailored exercise recommendation with a plain-language rationale.
class LearningRecommendation {
  const LearningRecommendation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.priority,
    required this.actionKind,
    required this.estimatedMinutes,
    this.topicId,
    this.conversationId,
    this.gameMode,
  });

  final String id;
  final String title;
  final String subtitle;
  final String reason;
  final RecommendationPriority priority;
  final RecommendationActionKind actionKind;
  final int estimatedMinutes;
  final String? topicId;
  final String? conversationId;
  final GameModeKind? gameMode;
}

/// High-level diagnostic summary describing the learner's current profile.
class LearnerInsight {
  const LearnerInsight({
    required this.readinessLabel,
    required this.coachingMessage,
    required this.focusTopics,
    required this.strongTopics,
    required this.recommendedCount,
  });

  final String readinessLabel;
  final String coachingMessage;
  final List<String> focusTopics;
  final List<String> strongTopics;
  final int recommendedCount;
}
