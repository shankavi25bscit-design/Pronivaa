import 'package:flutter/material.dart';

import '../models/gamification_reward.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/achievement_badge_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_summary_card.dart';

/// Unified Gamification Hub displaying Points, Level, Learning Streaks,
/// Achievement Badges, and Unlockable Rewards.
class GamificationHubScreen extends StatelessWidget {
  const GamificationHubScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    final points = GamificationCalculator.totalPoints(
      gameXp: appState.totalGameXp,
      attemptCount: appState.attempts.length,
      conversationCount: appState.completedConversationsCount,
      unlockedBadges: appState.unlockedAchievementsCount,
    );
    final level = (points ~/ 150) + 1;
    final pointsIntoLevel = points % 150;
    final levelProgress = pointsIntoLevel / 150.0;
    final badges = appState.achievements;
    final rewards = GamificationCalculator.buildRewards(
      points: points,
      streakDays: appState.practiceStreakDays,
      masteredTopics: appState.topicsMasteredCount,
      unlockedBadges: appState.unlockedAchievementsCount,
    );
    final unlockedRewards = rewards.where((r) => r.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Points, Badges & Rewards'),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Points & Level Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFD97706),
                  Color(0xFFEA580C),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(42),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Level $level · ${appState.playerRankTitle}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$points pts',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Keep your momentum going!',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${150 - pointsIntoLevel} pts to Level ${level + 1}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(235),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: levelProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withAlpha(65),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Learning Streaks & Summary Stats
          Row(
            children: [
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Learning Streak',
                  value: '${appState.practiceStreakDays}d',
                  accentColor: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.military_tech_rounded,
                  label: 'Badges',
                  value: '${appState.unlockedAchievementsCount}/${badges.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatSummaryCard(
                  icon: Icons.card_giftcard_rounded,
                  label: 'Rewards',
                  value: '$unlockedRewards/${rewards.length}',
                  accentColor: successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 3. Unlockable Rewards
          Text(
            'Unlockable Rewards',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (final reward in rewards) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: reward.isUnlocked
                      ? successColor.withAlpha(140)
                      : colorScheme.outlineVariant.withAlpha(130),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: reward.isUnlocked
                          ? successColor.withAlpha(isDark ? 45 : 24)
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      reward.isUnlocked
                          ? Icons.emoji_events_rounded
                          : Icons.lock_outline_rounded,
                      color: reward.isUnlocked
                          ? successColor
                          : colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reward.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          reward.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: reward.isUnlocked
                          ? successColor.withAlpha(isDark ? 45 : 24)
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      reward.isUnlocked ? 'Unlocked' : reward.requirementLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: reward.isUnlocked
                            ? successColor
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),

          // 4. Achievement Badges
          Text(
            'Achievement Badges',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 820
                  ? 4
                  : (constraints.maxWidth >= 560 ? 3 : 2);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (context, index) {
                  return AchievementBadgeCard(badge: badges[index]);
                },
              );
            },
          ),
        ],
      ),
      ),
    );
  }
}
