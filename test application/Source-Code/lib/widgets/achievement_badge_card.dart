import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../theme/app_theme.dart';

/// Compact tile displaying an earned or in-progress learning achievement badge.
class AchievementBadgeCard extends StatelessWidget {
  const AchievementBadgeCard({
    super.key,
    required this.badge,
  });

  final AchievementBadge badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final unlocked = badge.isUnlocked;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Semantics(
      label: '${badge.title}. ${badge.description}. '
          '${unlocked ? 'Unlocked' : '${badge.currentValue} of ${badge.targetValue}'}',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unlocked
              ? badge.accentColor.withAlpha(isDark ? 42 : 20)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: unlocked
                ? badge.accentColor.withAlpha(135)
                : colorScheme.outlineVariant.withAlpha(140),
            width: unlocked ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: unlocked
                        ? badge.accentColor
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    badge.icon,
                    size: 18,
                    color: unlocked
                        ? Colors.white
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (unlocked)
                  Icon(
                    Icons.verified_rounded,
                    size: 18,
                    color: successColor,
                  )
                else
                  Text(
                    '${badge.currentValue}/${badge.targetValue}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              badge.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: unlocked
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              badge.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: badge.progress,
                minHeight: 5,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: unlocked ? badge.accentColor : colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
