import 'package:flutter/material.dart';

/// Shared visual shell for dedicated pronoun learning cards.
class _BasePronounLearningCard extends StatelessWidget {
  const _BasePronounLearningCard({
    required this.title,
    required this.badgeLabel,
    required this.icon,
    required this.accentColor,
    required this.summary,
    required this.pronouns,
    required this.example,
    required this.onTap,
  });

  final String title;
  final String badgeLabel;
  final IconData icon;
  final Color accentColor;
  final String summary;
  final List<String> pronouns;
  final String example;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accentColor.withAlpha(isDark ? 120 : 80),
              width: 1.4,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accentColor.withAlpha(isDark ? 36 : 18),
                colorScheme.surface,
              ],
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
                      color: accentColor.withAlpha(isDark ? 65 : 32),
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
                          title,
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
                            color: accentColor.withAlpha(isDark ? 55 : 26),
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
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: accentColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: pronouns.map((word) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withAlpha(isDark ? 45 : 22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      word,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  example,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dedicated learning card for Personal Pronouns.
class PersonalPronounLearningCard extends StatelessWidget {
  const PersonalPronounLearningCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      title: 'Personal Pronouns',
      badgeLabel: 'Subject & Object',
      icon: Icons.person_rounded,
      accentColor: const Color(0xFF2563EB),
      summary:
          'Replace specific people or things. Use I/he/she/we/they as subjects and me/him/her/us/them as objects.',
      pronouns: const ['I', 'me', 'you', 'he', 'she', 'we', 'they'],
      example: 'Example: "Priya and I finished early, so the team thanked us."',
      onTap: onTap,
    );
  }
}

/// Dedicated learning card for Possessive Pronouns.
class PossessivePronounLearningCard extends StatelessWidget {
  const PossessivePronounLearningCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      title: 'Possessive Pronouns',
      badgeLabel: 'Ownership · No Apostrophe',
      icon: Icons.key_rounded,
      accentColor: const Color(0xFF059669),
      summary:
          'Show who owns something and stand alone without a noun right after them.',
      pronouns: const ['mine', 'yours', 'his', 'hers', 'ours', 'theirs'],
      example: 'Example: "Is this umbrella yours, or is it mine?"',
      onTap: onTap,
    );
  }
}

/// Dedicated learning card for Reflexive Pronouns.
class ReflexivePronounLearningCard extends StatelessWidget {
  const ReflexivePronounLearningCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      title: 'Reflexive Pronouns',
      badgeLabel: '-self / -selves',
      icon: Icons.loop_rounded,
      accentColor: const Color(0xFF7C3AED),
      summary:
          'Point back to the subject when someone does an action to or for themselves.',
      pronouns: const ['myself', 'yourself', 'himself', 'herself', 'themselves'],
      example: 'Example: "She taught herself how to bake sourdough bread."',
      onTap: onTap,
    );
  }
}

/// Dedicated learning card for Demonstrative Pronouns.
class DemonstrativePronounLearningCard extends StatelessWidget {
  const DemonstrativePronounLearningCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      title: 'Demonstrative Pronouns',
      badgeLabel: 'Near vs Far',
      icon: Icons.touch_app_rounded,
      accentColor: const Color(0xFFD97706),
      summary:
          'Point out specific items by distance or time: this/these for near, that/those for far.',
      pronouns: const ['this', 'that', 'these', 'those'],
      example: 'Example: "These are fresher than those on the top shelf."',
      onTap: onTap,
    );
  }
}

/// Dedicated learning card for Relative Pronouns.
class RelativePronounLearningCard extends StatelessWidget {
  const RelativePronounLearningCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _BasePronounLearningCard(
      title: 'Relative Pronouns',
      badgeLabel: 'Clause Connectors',
      icon: Icons.link_rounded,
      accentColor: const Color(0xFF0891B2),
      summary:
          'Connect a descriptive clause to a noun: who for people, which for things, that for both.',
      pronouns: const ['who', 'whom', 'whose', 'which', 'that'],
      example: 'Example: "The neighbor who helped us move brought mangoes."',
      onTap: onTap,
    );
  }
}
