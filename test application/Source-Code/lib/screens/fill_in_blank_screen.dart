import 'package:flutter/material.dart';

import '../data/fill_in_blank_data.dart';
import '../models/practice_attempt.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Interactive Fill-in-the-Blank exercise where learners type or tap a pronoun
/// to complete everyday sentences with instant feedback and scoring.
class FillInBlankScreen extends StatefulWidget {
  const FillInBlankScreen({
    super.key,
    required this.appState,
    this.items = kFillInBlankItems,
  });

  final AppState appState;
  final List<FillInBlankItem> items;

  @override
  State<FillInBlankScreen> createState() => _FillInBlankScreenState();
}

class _FillInBlankScreenState extends State<FillInBlankScreen> {
  final TextEditingController _controller = TextEditingController();
  int _currentIndex = 0;
  int _score = 0;
  bool _checked = false;
  bool _isCorrect = false;
  bool _showHint = false;
  bool _isCompleted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectWordBank(String word) {
    if (_checked) return;
    setState(() {
      _controller.text = word;
    });
  }

  void _checkAnswer() {
    final item = widget.items[_currentIndex];
    final typed = _controller.text.trim();
    if (typed.isEmpty) return;

    final correct =
        typed.toLowerCase() == item.correctPronoun.toLowerCase();
    setState(() {
      _checked = true;
      _isCorrect = correct;
      if (correct) _score++;
    });
  }

  Future<void> _nextItem() async {
    if (_currentIndex < widget.items.length - 1) {
      setState(() {
        _currentIndex++;
        _controller.clear();
        _checked = false;
        _isCorrect = false;
        _showHint = false;
      });
      return;
    }

    await widget.appState.recordAttempt(
      PracticeAttempt(
        id: 'fib-${DateTime.now().microsecondsSinceEpoch}',
        topicId: 'fill-in-blank',
        topicTitle: 'Fill in the Blank',
        mode: PracticeMode.quiz,
        score: _score,
        totalQuestions: widget.items.length,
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

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _controller.clear();
      _checked = false;
      _isCorrect = false;
      _showHint = false;
      _isCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = widget.items.length;

    if (_isCompleted) {
      final percent = total > 0 ? ((_score / total) * 100).round() : 0;
      return Scaffold(
        appBar: AppBar(title: const Text('Fill in the Blank')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, const Color(0xFF4F46E5)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.task_alt_rounded,
                      size: 46,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Exercise Complete!',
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
              FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Practice Again'),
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

    final item = widget.items[_currentIndex];
    final currentText = _controller.text.trim();
    final blankPreview = currentText.isEmpty ? '_____' : currentText;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fill in the Blank'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Text(
                'Sentence ${_currentIndex + 1} of $total',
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
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (_currentIndex + (_checked ? 1 : 0)) / total,
              minHeight: 7,
              backgroundColor: colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 18),

          // Sentence Card with Inline Blank Preview
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(140),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.categoryLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(text: item.beforeBlank),
                      TextSpan(
                        text: ' $blankPreview ',
                        style: TextStyle(
                          color: _checked
                              ? (_isCorrect ? successColor : colorScheme.error)
                              : colorScheme.primary,
                          backgroundColor: (_checked
                                  ? (_isCorrect
                                      ? successColor
                                      : colorScheme.error)
                                  : colorScheme.primary)
                              .withAlpha(28),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(text: item.afterBlank),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Word Bank Chips
          Text(
            'Tap a pronoun or type below:',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.wordBank.map((word) {
              final selected =
                  currentText.toLowerCase() == word.toLowerCase();
              return ChoiceChip(
                label: Text(word),
                selected: selected,
                onSelected: _checked ? null : (_) => _selectWordBank(word),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          TextField(
            controller: _controller,
            enabled: !_checked,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _checkAnswer(),
            decoration: const InputDecoration(
              labelText: 'Your pronoun',
              hintText: 'Type or tap a word above',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 10),

          if (_showHint && !_checked) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Hint: ${item.hint}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (!_checked)
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showHint = !_showHint),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: Text(_showHint ? 'Hide Hint' : 'Show Hint'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: currentText.isEmpty ? null : _checkAnswer,
                    child: const Text('Check Answer'),
                  ),
                ),
              ],
            )
          else ...[
            FeedbackBanner(
              isCorrect: _isCorrect,
              title: _isCorrect
                  ? 'Spot on! "${item.correctPronoun}"'
                  : 'Expected "${item.correctPronoun}"',
              explanation: item.explanation,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _nextItem,
              icon: Icon(
                _currentIndex < total - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.check_rounded,
                size: 18,
              ),
              label: Text(
                _currentIndex < total - 1 ? 'Next Sentence' : 'Finish Exercise',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
