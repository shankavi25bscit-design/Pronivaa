import 'package:flutter/material.dart';

import '../models/practice_attempt.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_summary_card.dart';
import '../widgets/topic_mastery_chart.dart';
import '../widgets/weekly_activity_chart.dart';

/// Detailed Performance Report combining visual charts, mode-by-mode
/// accuracy breakdown, and personalized diagnostic insights.
class PerformanceReportScreen extends StatelessWidget {
  const PerformanceReportScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  String _modeLabel(PracticeMode mode) {
    switch (mode) {
      case PracticeMode.quiz:
        return 'Quizzes & Exercises';
      case PracticeMode.guidedPractice:
        return 'Guided Practice';
      case PracticeMode.dailyExercise:
        return 'Daily Practice';
      case PracticeMode.game:
        return 'Pronoun Arcade';
      case PracticeMode.conversation:
        return 'Conversations';
      case PracticeMode.sentenceCorrection:
        return 'Sentence Correction';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final insight = appState.learnerInsight;
    final attempts = appState.attempts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Report'),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Performance Summary Header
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
                Text(
                  'Performance Summary',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  insight.readinessLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(235),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.coachingMessage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(215),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Key Metrics
          Row(
            children: [
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.analytics_outlined,
                  label: 'Overall',
                  value: '${appState.overallLearningScore}%',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Quiz Avg',
                  value: '${appState.averageQuizAccuracy}%',
                  accentColor: successColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Streak',
                  value: '${appState.practiceStreakDays}d',
                  accentColor: const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 3. Visual Charts
          WeeklyActivityChart(
            labels: appState.weeklyActivityLabels,
            counts: appState.weeklyActivityCounts,
          ),
          const SizedBox(height: 14),
          TopicMasteryChart(
            topics: appState.topics,
            masteryLookup: appState.masteryForTopic,
          ),
          const SizedBox(height: 20),

          // 4. Activity Breakdown Report
          Text(
            'Activity Breakdown',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(140),
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < PracticeMode.values.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final mode = PracticeMode.values[i];
                      final modeAttempts =
                          attempts.where((a) => a.mode == mode).toList();
                      final count = modeAttempts.length;
                      final avg = count == 0
                          ? 0
                          : (modeAttempts.fold<int>(
                                    0,
                                    (sum, a) => sum + a.percentage,
                                  ) /
                                  count)
                              .round();

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _modeLabel(mode),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$count session${count == 1 ? '' : 's'}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              count == 0 ? '—' : '$avg% avg',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: count == 0
                                    ? colorScheme.onSurfaceVariant
                                    : (avg >= 70
                                        ? successColor
                                        : colorScheme.primary),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  if (i < PracticeMode.values.length - 1)
                    Divider(
                      height: 1,
                      color: colorScheme.outlineVariant.withAlpha(100),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
