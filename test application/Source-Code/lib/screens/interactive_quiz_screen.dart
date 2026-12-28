import 'package:flutter/material.dart';

import '../data/pronoun_topics_data.dart';
import '../models/practice_attempt.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Interactive 4-option multiple-choice quiz with automatic live scoring,
/// instant explanation feedback, and final answer review.
class InteractiveQuizScreen extends StatefulWidget {
  const InteractiveQuizScreen({
    super.key,
    required this.appState,
    this.topic,
    this.questionCount = 8,
  });

  final AppState appState;
  final PronounTopic? topic;
  final int questionCount;

  @override
  State<InteractiveQuizScreen> createState() => _InteractiveQuizScreenState();
}

class _InteractiveQuizScreenState extends State<InteractiveQuizScreen> {
  static const List<String> _optionLabels = ['A', 'B', 'C', 'D'];

  late PronounTopic _quizTopic;
  int _currentIndex = 0;
  int _score = 0;
  int _streak = 0;
  int? _selectedOption;
  bool _isCompleted = false;
  final List<int> _chosenAnswers = [];

  @override
  void initState() {
    super.initState();
    _initQuiz();
  }

  void _initQuiz() {
    _quizTopic = widget.topic ??
        buildMixedQuizTopic(questionCount: widget.questionCount);
    _currentIndex = 0;
    _score = 0;
    _streak = 0;
    _selectedOption = null;
    _isCompleted = false;
    _chosenAnswers.clear();
  }

  void _selectOption(int optionIndex) {
    if (_selectedOption != null || _isCompleted) return;
    final question = _quizTopic.questions[_currentIndex];
    final isCorrect = optionIndex == question.correctIndex;

    setState(() {
      _selectedOption = optionIndex;
      _chosenAnswers.add(optionIndex);
      if (isCorrect) {
        _score++;
        _streak++;
      } else {
        _streak = 0;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _quizTopic.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
      return;
    }

    await widget.appState.recordAttempt(
      PracticeAttempt(
        id: 'iquiz-${DateTime.now().microsecondsSinceEpoch}',
        topicId: _quizTopic.id,
        topicTitle: _quizTopic.title,
        mode: PracticeMode.quiz,
        score: _score,
        totalQuestions: _quizTopic.questions.length,
        confidenceRating: 0,
        practiceNote: '',
        completedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    if (_isCompleted) {
      final total = _quizTopic.questions.length;
      final percent = total > 0 ? ((_score / total) * 100).round() : 0;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Results'),
        ),
        body: ListView(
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
                    Icons.emoji_events_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Quiz Complete!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Score: $_score / $total ($percent%)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withAlpha(235),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Answer Review',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < _quizTopic.questions.length; i++) ...[
              Builder(
                builder: (context) {
                  final q = _quizTopic.questions[i];
                  final chosen =
                      i < _chosenAnswers.length ? _chosenAnswers[i] : -1;
                  final correct = chosen == q.correctIndex;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: correct ? successColor : colorScheme.error,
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
                        const SizedBox(height: 6),
                        Text(
                          'Your answer: ${chosen >= 0 ? q.options[chosen] : "-"} · Correct: ${q.options[q.correctIndex]}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: correct ? successColor : colorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          q.explanation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => setState(_initQuiz),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Play Again'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }

    final question = _quizTopic.questions[_currentIndex];
    final total = _quizTopic.questions.length;
    final hasAnswered = _selectedOption != null;
    final isCorrect = _selectedOption == question.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Quiz'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Live Progress & Automatic Score Header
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
                  'Score: $_score/$total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_streak >= 2) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withAlpha(32),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Streak $_streak',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFD97706),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (_currentIndex + (hasAnswered ? 1 : 0)) / total,
              minHeight: 7,
              backgroundColor: colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 18),

          // Question Prompt Card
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
              question.prompt,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4 Option Cards (A, B, C, D)
          for (var i = 0; i < question.options.length && i < 4; i++) ...[
            Builder(
              builder: (context) {
                final isSelected = _selectedOption == i;
                final isRightOption = i == question.correctIndex;
                Color borderColor = colorScheme.outlineVariant.withAlpha(140);
                Color bgColor = colorScheme.surface;
                if (hasAnswered) {
                  if (isRightOption) {
                    borderColor = successColor;
                    bgColor = successColor.withAlpha(isDark ? 34 : 18);
                  } else if (isSelected) {
                    borderColor = colorScheme.error;
                    bgColor = colorScheme.errorContainer.withAlpha(150);
                  }
                }

                return Material(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: hasAnswered ? null : () => _selectOption(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 1.4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: hasAnswered && isRightOption
                                  ? successColor
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _optionLabels[i],
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: hasAnswered && isRightOption
                                    ? Colors.white
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              question.options[i],
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (hasAnswered && isRightOption)
                            Icon(Icons.check_circle_rounded, color: successColor)
                          else if (hasAnswered && isSelected && !isRightOption)
                            Icon(Icons.cancel_rounded, color: colorScheme.error),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],

          // Instant Feedback Banner
          if (hasAnswered) ...[
            const SizedBox(height: 6),
            FeedbackBanner(
              isCorrect: isCorrect,
              title: isCorrect ? 'Correct! +1 point' : 'Not quite right',
              explanation: question.explanation,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _nextQuestion,
              icon: Icon(
                _currentIndex < total - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.check_rounded,
                size: 18,
              ),
              label: Text(
                _currentIndex < total - 1 ? 'Next Question' : 'See Final Score',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
