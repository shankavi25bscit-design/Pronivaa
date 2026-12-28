import 'package:flutter/material.dart';

import '../data/personal_pronoun_lessons_data.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'topic_detail_screen.dart';

/// Focused lesson screen for Personal Pronouns covering Subject Pronouns,
/// Object Pronouns, everyday examples, and interactive practice questions.
class PersonalPronounLessonScreen extends StatefulWidget {
  const PersonalPronounLessonScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<PersonalPronounLessonScreen> createState() =>
      _PersonalPronounLessonScreenState();
}

class _PersonalPronounLessonScreenState
    extends State<PersonalPronounLessonScreen> {
  final Map<String, int> _selectedAnswers = {};

  int get _correctCount {
    var count = 0;
    for (final q in kPersonalPronounQuestions) {
      if (_selectedAnswers[q.id] == q.correctIndex) {
        count++;
      }
    }
    return count;
  }

  PronounTopic? get _personalTopic {
    for (final topic in widget.appState.topics) {
      if (topic.id == 'personal') return topic;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final answeredCount = _selectedAnswers.length;
    final totalQuestions = kPersonalPronounQuestions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Pronoun Lessons'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Subject vs Object Overview
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  const Color(0xFF4F46E5),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subject & Object Pronouns',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Personal pronouns change form depending on their job in a sentence:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(235),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _RoleSummaryBox(
                        title: 'Subject',
                        subtitle: 'Does the action\n(before verb)',
                        words: 'I, you, he, she, it, we, they',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RoleSummaryBox(
                        title: 'Object',
                        subtitle: 'Receives the action\n(after verb/prep)',
                        words: 'me, you, him, her, it, us, them',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Subject -> Object Mapping Table
          Text(
            'Subject vs Object Guide',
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
                for (var i = 0; i < kSubjectObjectPairs.length; i++) ...[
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
                            Text(
                              kSubjectObjectPairs[i].personLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            _PronounTag(
                              label: 'Subject: ${kSubjectObjectPairs[i].subject}',
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            _PronounTag(
                              label: 'Object: ${kSubjectObjectPairs[i].object}',
                              color: const Color(0xFF059669),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kSubjectObjectPairs[i].example,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < kSubjectObjectPairs.length - 1)
                    Divider(
                      height: 1,
                      color: colorScheme.outlineVariant.withAlpha(100),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3. Real-Life Examples
          Text(
            'Everyday Examples',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          for (final ex in kPersonalPronounExamples) ...[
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
                      _PronounTag(
                        label: '${ex.kind} · ${ex.situation}',
                        color: ex.kind == 'Subject'
                            ? colorScheme.primary
                            : const Color(0xFF059669),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ex.highlightedPronoun,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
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

          // 4. Interactive Practice Questions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Practice Questions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$answeredCount/$totalQuestions answered · $_correctCount correct',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var qi = 0; qi < kPersonalPronounQuestions.length; qi++) ...[
            Builder(
              builder: (context) {
                final q = kPersonalPronounQuestions[qi];
                final selected = _selectedAnswers[q.id];
                final isAnswered = selected != null;
                final isCorrect = selected == q.correctIndex;
                final successColor = isDark
                    ? PronivaColors.successDark
                    : PronivaColors.successLight;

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
                        'Q${qi + 1}. ${q.prompt}',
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
                                setState(() {
                                  _selectedAnswers[q.id] = oi;
                                });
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
          if (_selectedAnswers.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => setState(() => _selectedAnswers.clear()),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset Practice Questions'),
            ),
          if (_personalTopic != null) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TopicDetailScreen(
                      appState: widget.appState,
                      topic: _personalTopic!,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Open Full Personal Pronouns Quiz'),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoleSummaryBox extends StatelessWidget {
  const _RoleSummaryBox({
    required this.title,
    required this.subtitle,
    required this.words,
  });

  final String title;
  final String subtitle;
  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(30),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withAlpha(230),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            words,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PronounTag extends StatelessWidget {
  const _PronounTag({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 45 : 22),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
