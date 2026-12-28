import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Semantic feedback banner shown after answering a practice question.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.isCorrect,
    required this.title,
    required this.explanation,
  });

  final bool isCorrect;
  final String title;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isCorrect
        ? (isDark
            ? PronivaColors.successContainerDark
            : PronivaColors.successContainerLight)
        : (isDark
            ? PronivaColors.hintContainerDark
            : PronivaColors.hintContainerLight);

    final accentColor = isCorrect
        ? (isDark ? PronivaColors.successDark : PronivaColors.successLight)
        : (isDark ? PronivaColors.hintDark : PronivaColors.hintLight);

    final icon = isCorrect ? Icons.check_circle_rounded : Icons.lightbulb_rounded;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withAlpha(90)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
