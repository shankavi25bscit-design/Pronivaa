import 'package:flutter/material.dart';

import '../models/practice_attempt.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/achievement_badge_card.dart';
import '../widgets/stat_summary_card.dart';
import '../widgets/weekly_activity_chart.dart';
import 'gamification_hub_screen.dart';
import 'performance_report_screen.dart';

/// Comprehensive progress tracking dashboard monitoring mastery, weekly
/// consistency, unlocked achievement badges, module milestones, and history.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  PracticeMode? _historyFilter;

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hour:$minute';
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear saved progress?'),
          content: const Text(
            'This will permanently remove your saved quiz scores, daily progress, game high scores, conversation progress, and guided sentences on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.appState.clearAllProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    final allAttempts = appState.attempts;
    final filteredAttempts = _historyFilter == null
        ? allAttempts
        : allAttempts.where((a) => a.mode == _historyFilter).toList();
    final badges = appState.achievements;
    final unlockedCount = appState.unlockedAchievementsCount;
    final overallPercent = appState.overallLearningScore;
    final todayDone =
        appState.completedCountForSet(appState.todayDayKey, appState.todaysDailySet);
    final todayTotal = appState.todaysDailySet.exercises.length;
    final convDone = appState.completedConversationsCount;
    final convTotal = appState.conversationLessons.length;
    final learnerName = appState.currentUser?.fullName.trim().isNotEmpty == true
        ? appState.currentUser!.fullName
        : 'Your';
    final quizAttempts = allAttempts
        .where((a) => a.mode == PracticeMode.quiz)
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 1. Overall Progress Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.tertiary,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: (overallPercent / 100.0).clamp(0.0, 1.0),
                      strokeWidth: 8,
                      backgroundColor: colorScheme.onPrimary.withAlpha(55),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Text(
                        '$overallPercent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      learnerName == 'Your'
                          ? 'Your Dashboard'
                          : "$learnerName's Dashboard",
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Overall Progress · Level ${appState.playerLevel} (${appState.playerRankTitle})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimary.withAlpha(232),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.onPrimary.withAlpha(42),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '$unlockedCount/${badges.length} badges',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.onPrimary.withAlpha(42),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${appState.totalGameXp} XP',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. KPI Grid
        Row(
          children: [
            Expanded(
              child: StatSummaryCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Streak',
                value: '${appState.practiceStreakDays}d',
                accentColor: const Color(0xFFD97706),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatSummaryCard(
                icon: Icons.track_changes_rounded,
                label: 'Quiz Avg',
                value: '${appState.averageQuizAccuracy}%',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatSummaryCard(
                icon: Icons.history_rounded,
                label: 'Sessions',
                value: '${allAttempts.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatSummaryCard(
                icon: Icons.workspace_premium_outlined,
                label: 'Mastered',
                value:
                    '${appState.topicsMasteredCount}/${appState.topics.length}',
                accentColor: successColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Material(
          color: colorScheme.primaryContainer.withAlpha(155),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PerformanceReportScreen(appState: appState),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'View Performance Report & Charts',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Weekly trends, topic mastery chart & mode breakdown',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: const Color(0xFFD97706).withAlpha(isDark ? 36 : 22),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GamificationHubScreen(appState: appState),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Points, Badges & Rewards',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Track learning streaks, XP level & unlockable rewards',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFD97706),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 2b. Completed Lessons & Quiz Scores
        Text(
          'Completed Lessons',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pronoun Topics Practiced',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${appState.topicsPracticedCount}/${appState.topics.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final topic in appState.topics.take(5)) ...[
                Builder(
                  builder: (context) {
                    final mastery = appState.masteryForTopic(topic.id);
                    final pct = (mastery * 100).round();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                topic.title,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: pct >= 70
                                      ? successColor
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: mastery.clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              color: pct >= 70
                                  ? successColor
                                  : colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          'Quiz Scores',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (quizAttempts.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(130),
              ),
            ),
            child: Text(
              'No quizzes completed yet. Take an Interactive Quiz to see your scores here.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final quiz in quizAttempts) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(130),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.quiz_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      quiz.topicTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${quiz.score}/${quiz.totalQuestions} (${quiz.percentage}%)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: quiz.percentage >= 70
                          ? successColor
                          : colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 16),

        // 3. Weekly Activity Bar Chart
        WeeklyActivityChart(
          labels: appState.weeklyActivityLabels,
          counts: appState.weeklyActivityCounts,
        ),
        const SizedBox(height: 22),

        // 4. Learning Milestones Breakdown
        Text(
          'Learning Milestones',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
          ),
          child: Column(
            children: [
              _MilestoneRow(
                icon: Icons.auto_awesome_rounded,
                label: 'Visual Tutorial',
                valueLabel: appState.settings.hasCompletedTutorial
                    ? 'Completed'
                    : 'Not started',
                progress: appState.settings.hasCompletedTutorial ? 1.0 : 0.0,
                color: const Color(0xFF7C3AED),
              ),
              const SizedBox(height: 14),
              _MilestoneRow(
                icon: Icons.calendar_today_rounded,
                label: "Today's Daily Plan",
                valueLabel: '$todayDone/$todayTotal done',
                progress: todayTotal > 0 ? todayDone / todayTotal : 0.0,
                color: const Color(0xFF0891B2),
              ),
              const SizedBox(height: 14),
              _MilestoneRow(
                icon: Icons.forum_rounded,
                label: 'Everyday Conversations',
                valueLabel: '$convDone/$convTotal practiced',
                progress: convTotal > 0 ? convDone / convTotal : 0.0,
                color: const Color(0xFF059669),
              ),
              const SizedBox(height: 14),
              _MilestoneRow(
                icon: Icons.sports_esports_rounded,
                label: 'Arcade Level Progress',
                valueLabel: '${appState.totalGameXp % 100}/100 XP',
                progress: appState.xpProgressToNextLevel,
                color: const Color(0xFFE11D48),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 5. Achievements Shelf
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Achievements',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '$unlockedCount of ${badges.length} unlocked',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.08,
          ),
          itemCount: badges.length,
          itemBuilder: (context, index) =>
              AchievementBadgeCard(badge: badges[index]),
        ),
        const SizedBox(height: 24),

        // 6. Topic Mastery Bars
        Text(
          'Mastery by Pronoun Type',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < appState.topics.length; i++) ...[
                Builder(
                  builder: (context) {
                    final topic = appState.topics[i];
                    final mastery = appState.masteryForTopic(topic.id);
                    final percent = (mastery * 100).round();
                    final mastered = mastery >= 0.8;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                topic.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: mastered
                                    ? successColor
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: mastery,
                            minHeight: 7,
                            backgroundColor:
                                colorScheme.surfaceContainerHighest,
                            color: mastered
                                ? successColor
                                : colorScheme.primary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (i != appState.topics.length - 1)
                  const SizedBox(height: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 7. Filterable Saved History
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Saved History',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (allAttempts.isNotEmpty)
              TextButton.icon(
                onPressed: () => _confirmReset(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Clear'),
              ),
          ],
        ),
        if (allAttempts.isNotEmpty) ...[
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _historyFilter == null,
                  onSelected: (_) => setState(() => _historyFilter = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Quizzes'),
                  selected: _historyFilter == PracticeMode.quiz,
                  onSelected: (_) =>
                      setState(() => _historyFilter = PracticeMode.quiz),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Daily'),
                  selected: _historyFilter == PracticeMode.dailyExercise,
                  onSelected: (_) => setState(
                    () => _historyFilter = PracticeMode.dailyExercise,
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Dialogues'),
                  selected: _historyFilter == PracticeMode.conversation,
                  onSelected: (_) => setState(
                    () => _historyFilter = PracticeMode.conversation,
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Fixes'),
                  selected: _historyFilter == PracticeMode.sentenceCorrection,
                  onSelected: (_) => setState(
                    () => _historyFilter = PracticeMode.sentenceCorrection,
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Games'),
                  selected: _historyFilter == PracticeMode.game,
                  onSelected: (_) =>
                      setState(() => _historyFilter = PracticeMode.game),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Guided'),
                  selected: _historyFilter == PracticeMode.guidedPractice,
                  onSelected: (_) => setState(
                    () => _historyFilter = PracticeMode.guidedPractice,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ] else
          const SizedBox(height: 8),

        if (allAttempts.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.insights_outlined,
                  size: 40,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Your progress starts here',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Complete a quiz, daily exercise, dialogue, or mini-game to unlock badges and track your growth offline.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => appState.setTab(2),
                  child: const Text('Go to Practice'),
                ),
              ],
            ),
          )
        else if (filteredAttempts.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border:
                  Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
            ),
            child: Text(
              'No saved sessions in this category yet.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final attempt in filteredAttempts) ...[
            _HistoryCard(
              attempt: attempt,
              formattedDate: _formatDate(attempt.completedAt),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String valueLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(28),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    valueLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.attempt,
    required this.formattedDate,
  });

  final PracticeAttempt attempt;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isQuiz = attempt.mode == PracticeMode.quiz;
    final isDaily = attempt.mode == PracticeMode.dailyExercise;
    final isGame = attempt.mode == PracticeMode.game;
    final isConversation = attempt.mode == PracticeMode.conversation;
    final isCorrection = attempt.mode == PracticeMode.sentenceCorrection;
    final IconData modeIcon = isQuiz
        ? Icons.quiz_outlined
        : (isDaily
            ? Icons.calendar_today_rounded
            : (isGame
                ? Icons.sports_esports_rounded
                : (isConversation
                    ? Icons.forum_rounded
                    : (isCorrection
                        ? Icons.spellcheck_rounded
                        : Icons.edit_note_rounded))));
    final String badgeText = (isQuiz || isCorrection)
        ? '${attempt.score}/${attempt.totalQuestions}'
        : (isDaily || isConversation
            ? (attempt.score > 0 ? 'Done' : 'Saved')
            : (isGame ? '${attempt.score}%' : '${attempt.confidenceRating}/5'));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isQuiz
                      ? colorScheme.primaryContainer
                      : colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  modeIcon,
                  size: 18,
                  color: isQuiz
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attempt.topicTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formattedDate,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withAlpha(170),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  badgeText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (!isQuiz && attempt.practiceNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '"${attempt.practiceNote}"',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
