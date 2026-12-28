import 'package:flutter/material.dart';

import '../models/pronoun_topic.dart';
import '../theme/app_theme.dart';

/// Reusable icon helper matching each pronoun topic ID.
IconData iconForPronounTopic(String topicId) {
  switch (topicId) {
    case 'personal':
      return Icons.people_outline_rounded;
    case 'possessive':
      return Icons.inventory_2_outlined;
    case 'reflexive':
      return Icons.sync_rounded;
    case 'demonstrative':
      return Icons.touch_app_outlined;
    case 'interrogative':
      return Icons.help_outline_rounded;
    case 'relative':
      return Icons.link_rounded;
    case 'indefinite':
      return Icons.groups_outlined;
    case 'reciprocal':
      return Icons.swap_horiz_rounded;
    default:
      return Icons.menu_book_outlined;
  }
}

/// Accessible card showing a pronoun topic, sample words, category, and mastery.
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.topic,
    required this.mastery,
    required this.hasAttempts,
    required this.onTap,
  });

  final PronounTopic topic;
  final double mastery;
  final bool hasAttempts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isMastered = mastery >= 0.8;
    final masteryPercent = (mastery * 100).round();

    final badgeColor = isMastered
        ? (isDark ? PronivaColors.successDark : PronivaColors.successLight)
        : colorScheme.primary;
    final badgeBg = isMastered
        ? (isDark
            ? PronivaColors.successContainerDark
            : PronivaColors.successContainerLight)
        : colorScheme.primaryContainer.withAlpha(170);

    final previewWords = topic.commonPronouns.take(4).join(', ');

    return Semantics(
      button: true,
      label: '${topic.title}. ${topic.subtitle}. '
          '${hasAttempts ? 'Best mastery $masteryPercent percent.' : 'Not started yet.'}',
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
                color: colorScheme.outlineVariant.withAlpha(140),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        iconForPronounTopic(topic.id),
                        color: colorScheme.onPrimaryContainer,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            topic.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hasAttempts
                            ? (isMastered ? 'Mastered' : '$masteryPercent%')
                            : topic.category.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isMastered
                              ? badgeColor
                              : (hasAttempts
                                  ? colorScheme.primary
                                  : colorScheme.onPrimaryContainer),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Examples: $previewWords${topic.commonPronouns.length > 4 ? '...' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasAttempts) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: mastery.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      color: badgeColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
