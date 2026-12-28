import 'package:flutter/material.dart';

import '../models/pronoun_topic.dart';
import '../theme/app_theme.dart';

/// Visual bar chart showing mastery percentage across pronoun topics.
class TopicMasteryChart extends StatelessWidget {
  const TopicMasteryChart({
    super.key,
    required this.topics,
    required this.masteryLookup,
  });

  final List<PronounTopic> topics;
  final double Function(String topicId) masteryLookup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pronoun Mastery Chart',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '8 Types',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 124,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: topics.map((topic) {
                final mastery = masteryLookup(topic.id).clamp(0.0, 1.0);
                final pct = (mastery * 100).round();
                final barFraction = mastery == 0 ? 0.08 : mastery.clamp(0.18, 1.0);
                final barColor = mastery == 0
                    ? colorScheme.surfaceContainerHighest
                    : (pct >= 70 ? successColor : colorScheme.primary);

                return Expanded(
                  child: Semantics(
                    label: '${topic.title}: $pct%',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          pct > 0 ? '$pct%' : '',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: pct >= 70
                                ? successColor
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: barFraction,
                              widthFactor: 0.56,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          topic.title.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
