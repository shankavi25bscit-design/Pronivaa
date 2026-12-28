import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recommendation_card.dart';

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
          body: ListView(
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
            ],
          ),
        );
      },
    );
  }
}
