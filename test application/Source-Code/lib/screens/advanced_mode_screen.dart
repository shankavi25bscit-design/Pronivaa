import 'package:flutter/material.dart';

import '../data/advanced_mode_data.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Advanced Learning Mode featuring complex sentences, challenging exercises,
/// and a clause-mastery grammar activity.
class AdvancedModeScreen extends StatefulWidget {
  const AdvancedModeScreen({super.key});

  @override
  State<AdvancedModeScreen> createState() => _AdvancedModeScreenState();
}

class _AdvancedModeScreenState extends State<AdvancedModeScreen> {
  final Map<String, int> _exerciseAnswers = {};
  final Map<String, int> _activityAnswers = {};

  int get _exerciseScore {
    var score = 0;
    for (final ex in kAdvancedExercises) {
      if (_exerciseAnswers[ex.id] == ex.correctIndex) score++;
    }
    return score;
  }

  int get _activityScore {
    var score = 0;
    for (final item in kAdvancedGrammarActivities) {
      if (_activityAnswers[item.id] == item.correctIndex) score++;
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Learning Mode'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1E293B),
                  Color(0xFF312E81),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(36),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Complex Grammar & Clauses',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Master Nuanced Pronouns',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tackle embedded clauses, who vs. whom, formal agreement, and compound prepositional objects.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(230),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 1. Complex Sentence Breakdowns
          Text(
            'Complex Sentence Breakdowns',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (final lesson in kAdvancedLessons) ...[
            Container(
              padding: const EdgeInsets.all(18),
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
                    children: [
                      Expanded(
                        child: Text(
                          lesson.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          lesson.highlightedPronoun,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lesson.ruleSummary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"${lesson.complexSentence}"',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lesson.breakdownNote,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 2. Challenging Exercises
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Challenging Exercises',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Score: $_exerciseScore/${kAdvancedExercises.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final ex in kAdvancedExercises) ...[
            Builder(
              builder: (context) {
                final selected = _exerciseAnswers[ex.id];
                final isAnswered = selected != null;
                final isCorrect = selected == ex.correctIndex;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isAnswered
                          ? (isCorrect ? successColor : colorScheme.error)
                          : colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.prompt,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var oi = 0; oi < ex.options.length; oi++)
                            ChoiceChip(
                              label: Text(ex.options[oi]),
                              selected: selected == oi,
                              onSelected: (_) {
                                setState(() => _exerciseAnswers[ex.id] = oi);
                              },
                            ),
                        ],
                      ),
                      if (isAnswered) ...[
                        const SizedBox(height: 10),
                        FeedbackBanner(
                          isCorrect: isCorrect,
                          title: isCorrect ? 'Sharp grammar!' : 'Review this rule',
                          explanation: ex.explanation,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],

          // 3. Grammar Activity: Clause Mastery
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Grammar Activity: Clause Mastery',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$_activityScore/${kAdvancedGrammarActivities.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in kAdvancedGrammarActivities) ...[
            Builder(
              builder: (context) {
                final selected = _activityAnswers[item.id];
                final isAnswered = selected != null;
                final isCorrect = selected == item.correctIndex;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isAnswered
                          ? (isCorrect ? successColor : colorScheme.error)
                          : colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.focus,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (var oi = 0; oi < item.options.length; oi++) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: isAnswered
                                  ? null
                                  : () {
                                      setState(() {
                                        _activityAnswers[item.id] = oi;
                                      });
                                    },
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                side: BorderSide(
                                  color: isAnswered && oi == item.correctIndex
                                      ? successColor
                                      : colorScheme.outlineVariant,
                                ),
                              ),
                              child: Text(item.options[oi]),
                            ),
                          ),
                        ),
                      ],
                      if (isAnswered) ...[
                        const SizedBox(height: 6),
                        FeedbackBanner(
                          isCorrect: isCorrect,
                          title: isCorrect
                              ? 'Clause mastered!'
                              : 'Check the clause role',
                          explanation: item.explanation,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
