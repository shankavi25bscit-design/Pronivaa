import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/responsive_layout.dart';
import 'topic_detail_screen.dart';

/// Personalized Study Plan screen powered by [RecommendationEngine].
class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final insight = appState.learnerInsight;
        final recommendations = appState.recommendations;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Your Study Plan'),
          ),
          body: ResponsivePageBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      const Color(0xFF4F46E5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(46),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PERSONALIZED FOR YOU',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withAlpha(220),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              Text(
                                insight.readinessLabel,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      insight.coachingMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(238),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              if (insight.focusTopics.isNotEmpty ||
                  insight.strongTopics.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (insight.focusTopics.isNotEmpty) ...[
                        Text(
                          'Focus Areas to Strengthen',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? PronivaColors.hintDark
                                : PronivaColors.hintLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: insight.focusTopics.map((name) {
                            return Chip(
                              avatar: Icon(
                                Icons.trending_up_rounded,
                                size: 16,
                                color: isDark
                                    ? PronivaColors.hintDark
                                    : PronivaColors.hintLight,
                              ),
                              label: Text(name),
                              backgroundColor: isDark
                                  ? PronivaColors.hintContainerDark
                                  : PronivaColors.hintContainerLight,
                              side: BorderSide.none,
                            );
                          }).toList(),
                        ),
                      ],
                      if (insight.focusTopics.isNotEmpty &&
                          insight.strongTopics.isNotEmpty)
                        const SizedBox(height: 14),
                      if (insight.strongTopics.isNotEmpty) ...[
                        Text(
                          'Your Strengths',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? PronivaColors.successDark
                                : PronivaColors.successLight,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: insight.strongTopics.map((name) {
                            return Chip(
                              avatar: Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: isDark
                                    ? PronivaColors.successDark
                                    : PronivaColors.successLight,
                              ),
                              label: Text(name),
                              backgroundColor: isDark
                                  ? PronivaColors.successContainerDark
                                  : PronivaColors.successContainerLight,
                              side: BorderSide.none,
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended Next Steps',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${recommendations.length} picks',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < recommendations.length; i++) ...[
                RecommendationCard(
                  recommendation: recommendations[i],
                  isHighlighted: i == 0,
                  onTap: () => launchRecommendation(
                    context,
                    appState,
                    recommendations[i],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              // Suggested Lessons Based on Quiz Scores & Performance
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final reviewTopics = appState.topics.where((t) {
                    return appState.isTopicStarted(t.id) &&
                        appState.masteryForTopic(t.id) < 0.75;
                  }).toList();
                  final nextTopics = appState.topics
                      .where((t) => !appState.isTopicStarted(t.id))
                      .take(2)
                      .toList();
                  final suggested = [...reviewTopics, ...nextTopics];
                  final successColor = isDark
                      ? PronivaColors.successDark
                      : PronivaColors.successLight;

                  if (suggested.isEmpty) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Suggested Lessons for You',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final topic in suggested.take(4)) ...[
                        Builder(
                          builder: (context) {
                            final started = appState.isTopicStarted(topic.id);
                            final pct =
                                (appState.masteryForTopic(topic.id) * 100)
                                    .round();
                            final reason = started
                                ? 'Quiz mastery $pct% · Review lesson & examples'
                                : 'Not started yet · Recommended next lesson';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: started
                                      ? colorScheme.error.withAlpha(110)
                                      : colorScheme.primary.withAlpha(90),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          topic.title,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          reason,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: started
                                                ? colorScheme.error
                                                : successColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  FilledButton.tonal(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => TopicDetailScreen(
                                            appState: appState,
                                            topic: topic,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(started ? 'Review' : 'Start'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}
