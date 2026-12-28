import 'package:flutter/material.dart';

import '../data/pronoun_topics_data.dart';
import '../models/game_score.dart';
import '../models/learning_recommendation.dart';
import '../models/practice_attempt.dart';
import '../screens/activity_session_screen.dart';
import '../screens/beginner_tutorial_screen.dart';
import '../screens/conversation_detail_screen.dart';
import '../screens/daily_practice_screen.dart';
import '../screens/game_play_screen.dart';
import '../screens/topic_detail_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Launches the matching Proniva screen for a [LearningRecommendation].
void launchRecommendation(
  BuildContext context,
  AppState appState,
  LearningRecommendation rec,
) {
  final Widget destination;
  switch (rec.actionKind) {
    case RecommendationActionKind.tutorial:
      destination = BeginnerTutorialScreen(appState: appState);
    case RecommendationActionKind.topicLesson:
      destination = TopicDetailScreen(
        appState: appState,
        topic: appState.topicById(rec.topicId ?? appState.topics.first.id),
      );
    case RecommendationActionKind.topicQuiz:
      destination = ActivitySessionScreen(
        appState: appState,
        topic: appState.topicById(rec.topicId ?? appState.topics.first.id),
        mode: PracticeMode.quiz,
      );
    case RecommendationActionKind.guidedPractice:
      destination = ActivitySessionScreen(
        appState: appState,
        topic: appState.topicById(rec.topicId ?? appState.topics.first.id),
        mode: PracticeMode.guidedPractice,
      );
    case RecommendationActionKind.dailyPractice:
      destination = DailyPracticeScreen(appState: appState);
    case RecommendationActionKind.conversation:
      final lesson = appState.conversationLessons.firstWhere(
        (c) => c.id == rec.conversationId,
        orElse: () => appState.conversationLessons.first,
      );
      destination = ConversationDetailScreen(
        appState: appState,
        lesson: lesson,
      );
    case RecommendationActionKind.mixedQuiz:
      destination = ActivitySessionScreen(
        appState: appState,
        topic: buildMixedQuizTopic(questionCount: 8),
        mode: PracticeMode.quiz,
      );
    case RecommendationActionKind.game:
      destination = GamePlayScreen(
        appState: appState,
        mode: rec.gameMode ?? GameModeKind.typeMatcher,
      );
  }

  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => destination),
  );
}

/// Reusable card showing a personalized exercise recommendation and rationale.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.recommendation,
    required this.onTap,
    this.isHighlighted = false,
  });

  final LearningRecommendation recommendation;
  final VoidCallback onTap;
  final bool isHighlighted;

  IconData _iconForAction(RecommendationActionKind kind) {
    switch (kind) {
      case RecommendationActionKind.tutorial:
        return Icons.auto_awesome_rounded;
      case RecommendationActionKind.topicLesson:
        return Icons.menu_book_rounded;
      case RecommendationActionKind.topicQuiz:
        return Icons.quiz_rounded;
      case RecommendationActionKind.guidedPractice:
        return Icons.edit_note_rounded;
      case RecommendationActionKind.dailyPractice:
        return Icons.calendar_today_rounded;
      case RecommendationActionKind.conversation:
        return Icons.forum_rounded;
      case RecommendationActionKind.mixedQuiz:
        return Icons.shuffle_rounded;
      case RecommendationActionKind.game:
        return Icons.sports_esports_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final Color priorityBg;
    final Color priorityFg;
    switch (recommendation.priority) {
      case RecommendationPriority.high:
        priorityBg = isDark
            ? PronivaColors.hintContainerDark
            : PronivaColors.hintContainerLight;
        priorityFg = isDark ? PronivaColors.hintDark : PronivaColors.hintLight;
      case RecommendationPriority.medium:
        priorityBg = colorScheme.primaryContainer;
        priorityFg = colorScheme.onPrimaryContainer;
      case RecommendationPriority.explore:
        priorityBg = isDark
            ? PronivaColors.successContainerDark
            : PronivaColors.successContainerLight;
        priorityFg =
            isDark ? PronivaColors.successDark : PronivaColors.successLight;
    }

    return Semantics(
      button: true,
      label: '${recommendation.priority.label}: ${recommendation.title}. '
          '${recommendation.reason}',
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isHighlighted
                    ? colorScheme.primary.withAlpha(155)
                    : colorScheme.outlineVariant.withAlpha(140),
                width: isHighlighted ? 1.6 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: priorityBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        recommendation.priority.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: priorityFg,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '~${recommendation.estimatedMinutes} min',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: priorityBg.withAlpha(isDark ? 200 : 185),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForAction(recommendation.actionKind),
                        color: priorityFg,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recommendation.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            recommendation.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withAlpha(110),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.psychology_outlined,
                        size: 15,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          recommendation.reason,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
