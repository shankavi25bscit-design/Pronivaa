import 'package:flutter/material.dart';

import '../models/practice_attempt.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';

class _AssessmentItem {
  const _AssessmentItem({
    required this.topic,
    required this.question,
  });

  final PronounTopic topic;
  final PracticeQuestion question;
}

/// Comprehensive Final Assessment covering all 8 pronoun types with automatic
/// scoring and detailed per-type performance feedback.
class FinalAssessmentScreen extends StatefulWidget {
  const FinalAssessmentScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<FinalAssessmentScreen> createState() => _FinalAssessmentScreenState();
}

class _FinalAssessmentScreenState extends State<FinalAssessmentScreen> {
  static const List<String> _optionLabels = ['A', 'B', 'C', 'D'];

  late List<_AssessmentItem> _items;
  int _currentIndex = 0;
  final Map<int, int> _answers = {};
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _initAssessment();
  }

  void _initAssessment() {
    _items = widget.appState.topics
        .where((t) => t.questions.isNotEmpty)
        .map((t) => _AssessmentItem(topic: t, question: t.questions.first))
        .toList();
    _currentIndex = 0;
    _answers.clear();
    _isCompleted = false;
  }

  int get _score {
    var count = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_answers[i] == _items[i].question.correctIndex) {
        count++;
      }
    }
    return count;
  }

  String _performanceTier(int percent) {
    if (percent >= 90) return 'Pronoun Master';
    if (percent >= 75) return 'Proficient Communicator';
    if (percent >= 50) return 'Developing Skills';
    return 'Needs Review';
  }

  String _performanceSummary(int percent) {
    if (percent >= 90) {
      return 'Outstanding command across all 8 pronoun types. Your grammar and communication are clear and natural.';
    }
    if (percent >= 75) {
      return 'Strong overall accuracy. Review the flagged pronoun types below to reach mastery.';
    }
    if (percent >= 50) {
      return 'Solid foundation! Revisit the missed pronoun types and practice their examples.';
    }
    return 'Great effort starting the assessment. Use the feedback below to review each pronoun type step by step.';
  }

  Future<void> _submitOrNext() async {
    if (!_answers.containsKey(_currentIndex)) return;

    if (_currentIndex < _items.length - 1) {
      setState(() => _currentIndex++);
      return;
    }

    final total = _items.length;
    final finalScore = _score;
    await widget.appState.recordAttempt(
      PracticeAttempt(
        id: 'final-${DateTime.now().microsecondsSinceEpoch}',
        topicId: 'final-assessment',
        topicTitle: 'Final Pronoun Assessment',
        mode: PracticeMode.quiz,
        score: finalScore,
        totalQuestions: total,
        confidenceRating: 0,
        practiceNote: '',
        completedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _isCompleted = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final total = _items.length;

    if (_isCompleted) {
      final finalScore = _score;
      final percent = total > 0 ? ((finalScore / total) * 100).round() : 0;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Final Assessment Results'),
        ),
        body: ResponsivePageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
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
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 46,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _performanceTier(percent),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Score: $finalScore / $total ($percent%)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withAlpha(240),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _performanceSummary(percent),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(225),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Performance Feedback by Pronoun Type',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _items.length; i++) ...[
                Builder(
                  builder: (context) {
                    final item = _items[i];
                    final chosen = _answers[i] ?? -1;
                    final correct = chosen == item.question.correctIndex;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: correct ? successColor : colorScheme.error,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.topic.title,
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
                                  color: (correct
                                          ? successColor
                                          : colorScheme.error)
                                      .withAlpha(26),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  correct ? 'Correct' : 'Review Needed',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: correct
                                        ? successColor
                                        : colorScheme.error,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.question.prompt,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your answer: ${chosen >= 0 ? item.question.options[chosen] : "-"} · Correct: ${item.question.options[item.question.correctIndex]}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: correct ? successColor : colorScheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!correct) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.question.explanation,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => setState(_initAssessment),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retake Final Assessment'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      );
    }

    final current = _items[_currentIndex];
    final selectedOption = _answers[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Assessment'),
      ),
      body: ResponsivePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                Text(
                  'Question ${_currentIndex + 1} of $total',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    current.topic.title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / total,
                minHeight: 7,
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(140),
                ),
              ),
              child: Text(
                current.question.prompt,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < current.question.options.length && i < 4; i++) ...[
              Builder(
                builder: (context) {
                  final isSelected = selectedOption == i;
                  return Material(
                    color: isSelected
                        ? colorScheme.primaryContainer.withAlpha(150)
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _answers[_currentIndex] = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.outlineVariant.withAlpha(140),
                            width: isSelected ? 1.8 : 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _optionLabels[i],
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? colorScheme.onPrimary
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                current.question.options[i],
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: selectedOption == null ? null : _submitOrNext,
              icon: Icon(
                _currentIndex < total - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.done_all_rounded,
                size: 18,
              ),
              label: Text(
                _currentIndex < total - 1
                    ? 'Next Question'
                    : 'Submit Final Assessment',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
