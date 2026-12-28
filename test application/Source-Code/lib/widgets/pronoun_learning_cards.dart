import 'package:flutter/material.dart';

import '../models/learning_module_lesson.dart';

/// Separate, visually distinct learning cards for the five core pronoun types:
/// Personal, Possessive, Reflexive, Demonstrative, and Relative.

/// Card 1: Personal Pronouns (Subject vs. Object split).
class PersonalPronounCard extends StatelessWidget {
  const PersonalPronounCard({
    super.key,
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      unit: unit,
      accentColor: const Color(0xFF2563EB),
      icon: Icons.person_rounded,
      badgeLabel: 'Subject vs. Object',
      highlightWidget: const Row(
        children: [
          Expanded(
            child: _MiniCompareBox(
              title: 'Subject (Doer)',
              words: 'I · you · he · she · we · they',
              accentColor: Color(0xFF2563EB),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _MiniCompareBox(
              title: 'Object (Receiver)',
              words: 'me · you · him · her · us · them',
              accentColor: Color(0xFF2563EB),
            ),
          ),
        ],
      ),
      onPracticeTopic: onPracticeTopic,
    );
  }
}

/// Card 2: Possessive Pronouns (Ownership without apostrophes).
class PossessivePronounCard extends StatelessWidget {
  const PossessivePronounCard({
    super.key,
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      unit: unit,
      accentColor: const Color(0xFF059669),
      icon: Icons.key_rounded,
      badgeLabel: 'Ownership · No Apostrophe',
      highlightWidget: const _MiniCompareBox(
        title: 'Quick Rule',
        words: 'Stand alone without a noun: mine, yours, his, hers, ours, theirs',
        accentColor: Color(0xFF059669),
      ),
      onPracticeTopic: onPracticeTopic,
    );
  }
}

/// Card 3: Reflexive Pronouns (Mirror-back -self / -selves).
class ReflexivePronounCard extends StatelessWidget {
  const ReflexivePronounCard({
    super.key,
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      unit: unit,
      accentColor: const Color(0xFF7C3AED),
      icon: Icons.loop_rounded,
      badgeLabel: 'Subject = Object',
      highlightWidget: const _MiniCompareBox(
        title: 'Mirror Rule (-self / -selves)',
        words: 'One person: -self (myself) · Two or more: -selves (themselves)',
        accentColor: Color(0xFF7C3AED),
      ),
      onPracticeTopic: onPracticeTopic,
    );
  }
}

/// Card 4: Demonstrative Pronouns (Near vs. Far pointer grid).
class DemonstrativePronounCard extends StatelessWidget {
  const DemonstrativePronounCard({
    super.key,
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      unit: unit,
      accentColor: const Color(0xFFD97706),
      icon: Icons.near_me_rounded,
      badgeLabel: 'Near vs. Far',
      highlightWidget: const Row(
        children: [
          Expanded(
            child: _MiniCompareBox(
              title: 'Close By',
              words: 'this (1) · these (2+)',
              accentColor: Color(0xFFD97706),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: _MiniCompareBox(
              title: 'Farther Away',
              words: 'that (1) · those (2+)',
              accentColor: Color(0xFFD97706),
            ),
          ),
        ],
      ),
      onPracticeTopic: onPracticeTopic,
    );
  }
}

/// Card 5: Relative Pronouns (Clause connector guide).
class RelativePronounCard extends StatelessWidget {
  const RelativePronounCard({
    super.key,
    required this.unit,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      unit: unit,
      accentColor: const Color(0xFF0891B2),
      icon: Icons.link_rounded,
      badgeLabel: 'Clause Connector',
      highlightWidget: const _MiniCompareBox(
        title: 'Connector Guide',
        words: 'who (people) · which (things) · that (people or things) · whose (belonging)',
        accentColor: Color(0xFF0891B2),
      ),
      onPracticeTopic: onPracticeTopic,
    );
  }
}

class _MiniCompareBox extends StatelessWidget {
  const _MiniCompareBox({
    required this.title,
    required this.words,
    required this.accentColor,
  });

  final String title;
  final String words;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: accentColor.withAlpha(isDark ? 40 : 20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withAlpha(isDark ? 95 : 55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            words,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BasePronounLearningCard extends StatelessWidget {
  const _BasePronounLearningCard({
    required this.unit,
    required this.accentColor,
    required this.icon,
    required this.badgeLabel,
    required this.highlightWidget,
    required this.onPracticeTopic,
  });

  final LearningModuleUnit unit;
  final Color accentColor;
  final IconData icon;
  final String badgeLabel;
  final Widget highlightWidget;
  final VoidCallback onPracticeTopic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accentColor.withAlpha(isDark ? 120 : 85),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(isDark ? 55 : 28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unit.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withAlpha(isDark ? 48 : 24),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badgeLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Definition',
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(unit.definition, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          highlightWidget,
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withAlpha(130),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Simple Explanation',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(unit.simpleExplanation, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Real-Life Examples',
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final ex in unit.examples) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(100),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ex.contextLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withAlpha(isDark ? 55 : 26),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ex.highlightedPronoun,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"${ex.sentence}"',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ex.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: onPracticeTopic,
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Practice This Topic'),
            ),
          ),
        ],
      ),
    );
  }
}
