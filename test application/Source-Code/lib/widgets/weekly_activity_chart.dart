import 'package:flutter/material.dart';

/// Pure-Flutter Material 3 bar chart displaying activity counts over 7 days.
class WeeklyActivityChart extends StatelessWidget {
  const WeeklyActivityChart({
    super.key,
    required this.labels,
    required this.counts,
  }) : assert(labels.length == counts.length);

  final List<String> labels;
  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final maxValue = counts.fold<int>(1, (max, v) => v > max ? v : max);
    final total = counts.fold<int>(0, (sum, v) => sum + v);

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
                'Last 7 Days',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withAlpha(170),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$total activit${total == 1 ? 'y' : 'ies'}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(counts.length, (index) {
                final count = counts[index];
                final isToday = index == counts.length - 1;
                final barFraction =
                    count == 0 ? 0.08 : (count / maxValue).clamp(0.18, 1.0);
                final barColor = count == 0
                    ? colorScheme.surfaceContainerHighest
                    : (isToday
                        ? colorScheme.primary
                        : colorScheme.primary.withAlpha(155));

                return Expanded(
                  child: Semantics(
                    label: '${labels[index]}: $count activities',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          count > 0 ? '$count' : '',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          width: 24,
                          height: 64 * barFraction,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          labels[index],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
