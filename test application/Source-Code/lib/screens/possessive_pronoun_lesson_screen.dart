import 'package:flutter/material.dart';

import '../data/possessive_pronoun_lessons_data.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'topic_detail_screen.dart';

/// Focused lesson screen for Possessive Pronouns with clear explanations,
/// everyday examples, and two interactive practice activities.
class PossessivePronounLessonScreen extends StatefulWidget {
  const PossessivePronounLessonScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<PossessivePronounLessonScreen> createState() =>
      _PossessivePronounLessonScreenState();
}

class _PossessivePronounLessonScreenState
    extends State<PossessivePronounLessonScreen> {
  final Map<String, int> _quizAnswers = {};
  final Map<String, int> _fixAnswers = {};

  int get _quizCorrectCount {
    var count = 0;
    for (final q in kPossessiveQuestions) {
      if (_quizAnswers[q.id] == q.correctIndex) count++;
    }
    return count;
  }

  int get _fixCorrectCount {
    var count = 0;
    for (final item in kPossessiveFixItems) {
      if (_fixAnswers[item.id] == item.correctIndex) count++;
    }
    return count;
  }

  PronounTopic? get _possessiveTopic {
    for (final topic in widget.appState.topics) {
      if (topic.id == 'possessive') return topic;
    }
    return null;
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
        title: const Text('Possessive Pronoun Lessons'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Clear Explanation Hero
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF059669),
                  Color(0xFF0D9488),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Possessive Pronouns',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Possessive pronouns (mine, yours, his, hers, ours, theirs) show ownership and stand completely on their own—no noun or apostrophe needed.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(235),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(32),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Quick Rule: "my bag" (determiner + noun) -> "mine" (possessive pronoun alone). Never write your\'s, her\'s, our\'s, or their\'s.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Determiner vs Pronoun Guide
          Text(
            'Determiner vs Pronoun Guide',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(140),
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < kPossessivePairs.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                kPossessivePairs[i].determiner,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.arrow_forward_rounded, size: 16),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669)
                                    .withAlpha(isDark ? 45 : 24),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                kPossessivePairs[i].pronoun,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: const Color(0xFF059669),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kPossessivePairs[i].example,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (i < kPossessivePairs.length - 1)
                    Divider(
                      height: 1,
                      color: colorScheme.outlineVariant.withAlpha(100),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3. Everyday Examples
          Text(
            'Everyday Examples',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final ex in kPossessiveExamples) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(130),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ex.situation,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF059669),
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
                          color: const Color(0xFF059669)
                              .withAlpha(isDark ? 45 : 24),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ex.highlightedPronoun,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFF059669),
                            fontWeight: FontWeight.w800,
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
                    ex.tip,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),

          // 4. Activity 1: Choose the Right Possessive Pronoun
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Activity 1: Choose the Pronoun',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${_quizAnswers.length}/${kPossessiveQuestions.length} · $_quizCorrectCount correct',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF059669),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < kPossessiveQuestions.length; i++) ...[
            Builder(
              builder: (context) {
                final q = kPossessiveQuestions[i];
                final selected = _quizAnswers[q.id];
                final isAnswered = selected != null;
                final isCorrect = selected == q.correctIndex;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isAnswered
                          ? (isCorrect ? successColor : colorScheme.error)
                          : colorScheme.outlineVariant.withAlpha(130),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${i + 1}. ${q.prompt}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var oi = 0; oi < q.options.length; oi++)
                            ChoiceChip(
                              label: Text(q.options[oi]),
                              selected: selected == oi,
                              onSelected: (_) {
                                setState(() => _quizAnswers[q.id] = oi);
                              },
                            ),
                        ],
                      ),
                      if (isAnswered) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? successColor.withAlpha(isDark ? 38 : 22)
                                : colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${isCorrect ? "Correct!" : "Not quite."} ${q.explanation}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isCorrect
                                  ? successColor
                                  : colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],

          // 5. Activity 2: Fix the Apostrophe Mistake
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Activity 2: Fix the Apostrophe',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${_fixAnswers.length}/${kPossessiveFixItems.length} · $_fixCorrectCount fixed',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF059669),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in kPossessiveFixItems) ...[
            Builder(
              builder: (context) {
                final selected = _fixAnswers[item.id];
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
                          : colorScheme.outlineVariant.withAlpha(130),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.incorrectSentence,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var oi = 0; oi < item.options.length; oi++)
                            ChoiceChip(
                              label: Text(item.options[oi]),
                              selected: selected == oi,
                              onSelected: (_) {
                                setState(() => _fixAnswers[item.id] = oi);
                              },
                            ),
                        ],
                      ),
                      if (isAnswered) ...[
                        const SizedBox(height: 10),
                        Text(
                          '${isCorrect ? "Clean fix!" : "Try again."} ${item.explanation}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isCorrect ? successColor : colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          if (_quizAnswers.isNotEmpty || _fixAnswers.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _quizAnswers.clear();
                  _fixAnswers.clear();
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset Activities'),
            ),
          if (_possessiveTopic != null) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TopicDetailScreen(
                      appState: widget.appState,
                      topic: _possessiveTopic!,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Open Full Possessive Pronouns Quiz'),
            ),
          ],
        ],
      ),
    );
  }
}
