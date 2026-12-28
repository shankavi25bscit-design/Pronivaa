import 'package:flutter/material.dart';

import '../models/practice_attempt.dart';
import '../models/pronoun_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Stores a single answered MCQ item for the end-of-quiz Answer Review.
class _AnsweredQuestion {
  const _AnsweredQuestion({
    required this.question,
    required this.selectedIndex,
  });

  final PracticeQuestion question;
  final int selectedIndex;

  bool get isCorrect => selectedIndex == question.correctIndex;
}

/// Distraction-free session supporting interactive MCQ Quizzes (instant feedback)
/// and Guided Sentence Practice recording.
class ActivitySessionScreen extends StatefulWidget {
  const ActivitySessionScreen({
    super.key,
    required this.appState,
    required this.topic,
    required this.mode,
    this.customQuestions,
  });

  final AppState appState;
  final PronounTopic topic;
  final PracticeMode mode;
  final List<PracticeQuestion>? customQuestions;

  @override
  State<ActivitySessionScreen> createState() => _ActivitySessionScreenState();
}

class _ActivitySessionScreenState extends State<ActivitySessionScreen> {
  // Quiz state
  late final List<PracticeQuestion> _questions;
  int _questionIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  bool _answerSubmitted = false;
  bool _showHint = false;
  final List<_AnsweredQuestion> _responses = [];

  // Guided practice state
  final TextEditingController _sentenceController = TextEditingController();
  int _confidenceRating = 3;
  List<String> _detectedPronouns = [];

  // Shared completion state
  bool _isCompleted = false;
  bool _isSaving = false;
  PracticeAttempt? _savedAttempt;

  @override
  void initState() {
    super.initState();
    _questions = widget.customQuestions ?? widget.topic.questions;
  }

  @override
  void dispose() {
    _sentenceController.dispose();
    super.dispose();
  }

  /// Evaluates the chosen option immediately so learners get instant feedback.
  void _selectAndCheckOption(int index) {
    if (_answerSubmitted) return;
    final question = _questions[_questionIndex];
    final isCorrect = index == question.correctIndex;

    setState(() {
      _selectedOptionIndex = index;
      _answerSubmitted = true;
      _showHint = false;
      _responses.add(
        _AnsweredQuestion(question: question, selectedIndex: index),
      );
      if (isCorrect) {
        _score++;
        _currentStreak++;
        if (_currentStreak > _bestStreak) {
          _bestStreak = _currentStreak;
        }
      } else {
        _currentStreak = 0;
      }
    });
  }

  Future<void> _nextQuestionOrFinish() async {
    final isLast = _questionIndex >= _questions.length - 1;
    if (!isLast) {
      setState(() {
        _questionIndex++;
        _selectedOptionIndex = null;
        _answerSubmitted = false;
        _showHint = false;
      });
      return;
    }

    setState(() => _isSaving = true);
    final attempt = PracticeAttempt(
      id: 'quiz-${DateTime.now().microsecondsSinceEpoch}',
      topicId: widget.topic.id,
      topicTitle: widget.topic.title,
      mode: PracticeMode.quiz,
      score: _score,
      totalQuestions: _questions.length,
      confidenceRating: _score == _questions.length ? 5 : 4,
      practiceNote: '',
      completedAt: DateTime.now(),
    );
    await widget.appState.recordAttempt(attempt);
    if (!mounted) return;
    setState(() {
      _savedAttempt = attempt;
      _isCompleted = true;
      _isSaving = false;
    });
  }

  void _restartQuiz({List<PracticeQuestion>? onlyQuestions}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ActivitySessionScreen(
          appState: widget.appState,
          topic: widget.topic,
          mode: PracticeMode.quiz,
          customQuestions: onlyQuestions,
        ),
      ),
    );
  }

  void _onSentenceChanged(String value) {
    setState(() {
      _detectedPronouns =
          widget.appState.detectPronounsInText(widget.topic.id, value);
    });
  }

  Future<void> _saveGuidedPractice() async {
    final sentence = _sentenceController.text.trim();
    if (sentence.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write an everyday sentence before saving.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final attempt = PracticeAttempt(
      id: 'guided-${DateTime.now().microsecondsSinceEpoch}',
      topicId: widget.topic.id,
      topicTitle: widget.topic.title,
      mode: PracticeMode.guidedPractice,
      score: _detectedPronouns.isNotEmpty ? 1 : 0,
      totalQuestions: 1,
      confidenceRating: _confidenceRating,
      practiceNote: sentence,
      completedAt: DateTime.now(),
    );
    await widget.appState.recordAttempt(attempt);
    if (!mounted) return;
    setState(() {
      _savedAttempt = attempt;
      _isCompleted = true;
      _isSaving = false;
    });
  }

  String _encouragementMessage(int percentage) {
    if (percentage == 100) {
      return 'Perfect score! You nailed every pronoun in context.';
    }
    if (percentage >= 75) {
      return 'Great job! Review the few details below to lock in mastery.';
    }
    if (percentage >= 50) {
      return 'Solid start! Check the explanations below and retry the ones you missed.';
    }
    return 'Nice warm-up! Read each explanation below and try again anytime.';
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == PracticeMode.quiz
        ? (widget.topic.id == 'mixed'
            ? 'Mixed Pronoun Quiz'
            : '${widget.topic.title} Quiz')
        : 'Guided Practice';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _isCompleted
          ? _buildSummaryView(context)
          : (widget.mode == PracticeMode.quiz
              ? _buildQuizView(context)
              : _buildGuidedPracticeView(context)),
    );
  }

  Widget _buildQuizView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = _questions.length;
    final question = _questions[_questionIndex];
    final questionTopic = widget.appState.topicById(question.topicId);
    final progress = (_questionIndex + (_answerSubmitted ? 1 : 0)) / total;
    final isLast = _questionIndex == total - 1;
    final isCorrect =
        _answerSubmitted && _selectedOptionIndex == question.correctIndex;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          children: [
            Text(
              'Question ${_questionIndex + 1} of $total',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (_currentStreak >= 2) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? PronivaColors.hintContainerDark
                      : PronivaColors.hintContainerLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 14,
                      color: isDark
                          ? PronivaColors.hintDark
                          : PronivaColors.hintLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_currentStreak streak',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? PronivaColors.hintDark
                            : PronivaColors.hintLight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text(
              'Score: $_score',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      questionTopic.title,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!_answerSubmitted && questionTopic.keyRules.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      icon: Icon(
                        _showHint
                            ? Icons.visibility_off_outlined
                            : Icons.lightbulb_outline_rounded,
                        size: 16,
                      ),
                      label: Text(_showHint ? 'Hide hint' : 'Hint'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                question.prompt,
                style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
              ),
              if (_showHint && !_answerSubmitted) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? PronivaColors.hintContainerDark
                        : PronivaColors.hintContainerLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.tips_and_updates_outlined,
                        size: 16,
                        color: isDark
                            ? PronivaColors.hintDark
                            : PronivaColors.hintLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          questionTopic.keyRules.first,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!_answerSubmitted)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Tap an answer for instant feedback',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            label: question.options[i],
            optionLetter: String.fromCharCode(65 + i),
            isSelected: _selectedOptionIndex == i,
            isSubmitted: _answerSubmitted,
            isCorrectOption: i == question.correctIndex,
            isDark: isDark,
            onTap: () => _selectAndCheckOption(i),
          ),
          const SizedBox(height: 10),
        ],
        if (_answerSubmitted) ...[
          const SizedBox(height: 8),
          FeedbackBanner(
            isCorrect: isCorrect,
            title: isCorrect ? 'Nice work!' : 'Good try — here is why:',
            explanation: question.explanation,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _nextQuestionOrFinish,
              icon: Icon(
                isLast
                    ? Icons.fact_check_outlined
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(isLast ? 'Finish & See Review' : 'Next Question'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGuidedPracticeView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sample = widget.topic.examples.isNotEmpty
        ? widget.topic.examples.first
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withAlpha(150),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.topic.title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.topic.guidedPrompt,
                style: theme.textTheme.titleMedium?.copyWith(height: 1.35),
              ),
              if (sample != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Model example: "${sample.sentence}"',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Helpful words:',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: widget.topic.commonPronouns.map((word) {
            final used = _detectedPronouns.contains(word);
            return Chip(
              avatar: used
                  ? Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: isDark
                          ? PronivaColors.successDark
                          : PronivaColors.successLight,
                    )
                  : null,
              label: Text(word),
              backgroundColor: used
                  ? (isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight)
                  : colorScheme.surfaceContainerHighest,
              side: BorderSide.none,
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _sentenceController,
          onChanged: _onSentenceChanged,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Your everyday sentence',
            hintText: 'Type a real sentence you could say today...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _detectedPronouns.isEmpty
              ? 'Tip: Try including one of the pronoun words shown above.'
              : 'Detected: ${_detectedPronouns.join(', ')}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: _detectedPronouns.isEmpty
                ? colorScheme.onSurfaceVariant
                : (isDark
                    ? PronivaColors.successDark
                    : PronivaColors.successLight),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'How confident do you feel?',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) {
            final rating = index + 1;
            final selected = _confidenceRating == rating;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 4 ? 0 : 8),
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: 'Confidence $rating out of 5',
                  child: InkWell(
                    onTap: () => setState(() => _confidenceRating = rating),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        '$rating',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: selected
                              ? colorScheme.onPrimary
                              : colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isSaving ? null : _saveGuidedPractice,
            icon: const Icon(Icons.bookmark_added_outlined),
            label: const Text('Save Practice Session'),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final attempt = _savedAttempt!;
    final isQuiz = attempt.mode == PracticeMode.quiz;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final missedQuestions = [
      for (final r in _responses)
        if (!r.isCorrect) r.question,
    ];

    if (!isQuiz) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  size: 48,
                  color: successColor,
                ),
              ),
              const SizedBox(height: 20),
              Text('Practice Saved!', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Your sentence was saved offline with a confidence rating of ${attempt.confidenceRating}/5.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (attempt.practiceNote.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Text(
                    '"${attempt.practiceNote}"',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    widget.appState.setTab(3);
                  },
                  child: const Text('View Progress'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Lesson'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border:
                Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  attempt.percentage >= 75
                      ? Icons.emoji_events_rounded
                      : Icons.auto_awesome_rounded,
                  size: 42,
                  color: successColor,
                ),
              ),
              const SizedBox(height: 14),
              Text('Quiz Complete!', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                _encouragementMessage(attempt.percentage),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Score',
                      value: '${attempt.score}/${attempt.totalQuestions}',
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Accuracy',
                      value: '${attempt.percentage}%',
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Best Streak',
                      value: '$_bestStreak',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (missedQuestions.isNotEmpty) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _restartQuiz(onlyQuestions: missedQuestions),
              icon: const Icon(Icons.replay_rounded),
              label: Text(
                'Retry Missed (${missedQuestions.length})',
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _restartQuiz(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry All'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonal(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  widget.appState.setTab(3);
                },
                child: const Text('View Progress'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Answer Review',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _responses.length; i++) ...[
          _ReviewCard(
            index: i + 1,
            response: _responses[i],
            isDark: isDark,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.response,
    required this.isDark,
  });

  final int index;
  final _AnsweredQuestion response;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final question = response.question;
    final correctAnswer = question.options[question.correctIndex];
    final chosenAnswer = question.options[response.selectedIndex];
    final accentColor = response.isCorrect
        ? (isDark ? PronivaColors.successDark : PronivaColors.successLight)
        : colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withAlpha(110)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                response.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                size: 20,
                color: accentColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Question $index',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            question.prompt,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (!response.isCorrect)
            Text(
              'Your answer: $chosenAnswer',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          Text(
            'Correct answer: $correctAnswer',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? PronivaColors.successDark
                  : PronivaColors.successLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            question.explanation,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.optionLetter,
    required this.isSelected,
    required this.isSubmitted,
    required this.isCorrectOption,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final String optionLetter;
  final bool isSelected;
  final bool isSubmitted;
  final bool isCorrectOption;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color borderColor = colorScheme.outlineVariant;
    Color bgColor = colorScheme.surface;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isSubmitted) {
      if (isCorrectOption) {
        borderColor =
            isDark ? PronivaColors.successDark : PronivaColors.successLight;
        bgColor = isDark
            ? PronivaColors.successContainerDark
            : PronivaColors.successContainerLight;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = borderColor;
      } else if (isSelected) {
        borderColor = colorScheme.error;
        bgColor = colorScheme.errorContainer;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = colorScheme.error;
      }
    } else if (isSelected) {
      borderColor = colorScheme.primary;
      bgColor = colorScheme.primaryContainer.withAlpha(150);
    }

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isSubmitted ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor,
                width: isSelected || (isSubmitted && isCorrectOption) ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    optionLetter,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailingIcon != null)
                  Icon(trailingIcon, color: trailingColor, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
