import 'package:flutter/material.dart';

import '../data/beginner_tutorial_data.dart';
import '../models/tutorial_slide.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';
import 'pronoun_game_screen.dart';

/// Colorful, beginner-friendly swipeable visual tutorial covering all pronoun
/// basics with noun-to-pronoun swap visuals, comparisons, and a warm-up check.
class BeginnerTutorialScreen extends StatefulWidget {
  const BeginnerTutorialScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  State<BeginnerTutorialScreen> createState() => _BeginnerTutorialScreenState();
}

class _BeginnerTutorialScreenState extends State<BeginnerTutorialScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final Map<int, int> _warmupAnswers = {};

  int get _totalPages => kBeginnerTutorialSlides.length + 1;

  bool get _isOnWarmupPage => _currentPage == kBeginnerTutorialSlides.length;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final target = index.clamp(0, _totalPages - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishTutorial({bool openArcade = false}) async {
    await widget.appState.markTutorialCompleted();
    if (!mounted) return;

    if (openArcade) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PronounGameScreen(appState: widget.appState),
        ),
      );
      return;
    }

    Navigator.of(context).pop();
    widget.appState.setTab(1);
  }

  Color _currentAccentColor(BuildContext context) {
    if (_isOnWarmupPage) {
      return Theme.of(context).colorScheme.primary;
    }
    return kBeginnerTutorialSlides[_currentPage].accentColor;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = _currentAccentColor(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beginner Tutorial'),
        actions: [
          if (!_isOnWarmupPage)
            TextButton(
              onPressed: () => _goToPage(_totalPages - 1),
              child: const Text('Try Quiz'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: List.generate(_totalPages, (index) {
                final active = index == _currentPage;
                final done = index < _currentPage;
                final pillColor = index < kBeginnerTutorialSlides.length
                    ? kBeginnerTutorialSlides[index].accentColor
                    : colorScheme.primary;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index == _totalPages - 1 ? 0 : 6),
                    child: Semantics(
                      button: true,
                      label: index < kBeginnerTutorialSlides.length
                          ? 'Tutorial step ${index + 1}'
                          : 'Warm-up quiz',
                      child: GestureDetector(
                        onTap: () => _goToPage(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? pillColor
                                : (done
                                    ? pillColor.withAlpha(140)
                                    : colorScheme.surfaceContainerHighest),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _totalPages,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                if (index < kBeginnerTutorialSlides.length) {
                  return _TutorialSlidePage(
                    slide: kBeginnerTutorialSlides[index],
                  );
                }
                return _WarmupCheckPage(
                  answers: _warmupAnswers,
                  onPick: (qIndex, optionIndex) {
                    setState(() {
                      _warmupAnswers[qIndex] = optionIndex;
                    });
                    if (_warmupAnswers.length ==
                        kTutorialWarmupQuestions.length) {
                      widget.appState.markTutorialCompleted();
                    }
                  },
                  onExploreLessons: () => _finishTutorial(openArcade: false),
                  onPlayArcade: () => _finishTutorial(openArcade: true),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              top: BorderSide(color: colorScheme.outlineVariant.withAlpha(130)),
            ),
          ),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: _currentPage > 0
                    ? () => _goToPage(_currentPage - 1)
                    : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  onPressed: _isOnWarmupPage
                      ? () => _finishTutorial(openArcade: false)
                      : () => _goToPage(_currentPage + 1),
                  icon: Icon(
                    _isOnWarmupPage
                        ? Icons.menu_book_rounded
                        : Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _isOnWarmupPage
                        ? 'Finish Tutorial'
                        : (_currentPage == kBeginnerTutorialSlides.length - 1
                            ? 'Quick Warm-Up'
                            : 'Next'),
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

class _TutorialSlidePage extends StatelessWidget {
  const _TutorialSlidePage({required this.slide});

  final TutorialSlide slide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = slide.accentColor;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent,
                accent.withAlpha(205),
              ],
            ),
            borderRadius: BorderRadius.circular(26),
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
                      color: Colors.white.withAlpha(48),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      slide.stepLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(45),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(slide.icon, color: Colors.white, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                slide.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                slide.subtitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white.withAlpha(235),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                slide.explanation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withAlpha(242),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        if (slide.comparison != null) ...[
          const SizedBox(height: 18),
          _ComparisonCard(
            comparison: slide.comparison!,
            accentColor: accent,
          ),
        ],
        if (slide.swaps.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Easy Visual Swaps',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: slide.swaps.map((pair) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accent.withAlpha(90)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      pair.before,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: accent,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withAlpha(32),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        pair.after,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        if (slide.examples.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'See It in Action',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (final ex in slide.examples) ...[
            _HighlightedTutorialExample(
              example: ex,
              accentColor: accent,
            ),
            const SizedBox(height: 10),
          ],
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accent.withAlpha(24),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_rounded, color: accent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  slide.quickTip,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.comparison,
    required this.accentColor,
  });

  final TutorialComparison comparison;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withAlpha(140),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WITHOUT PRONOUNS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comparison.beforeSentence,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? PronivaColors.successContainerDark
                  : PronivaColors.successContainerLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WITH PRONOUNS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? PronivaColors.successDark
                        : PronivaColors.successLight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  comparison.afterSentence,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            comparison.takeaway,
            style: theme.textTheme.bodySmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightedTutorialExample extends StatelessWidget {
  const _HighlightedTutorialExample({
    required this.example,
    required this.accentColor,
  });

  final TutorialExample example;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lowerSentence = example.sentence.toLowerCase();
    final lowerFocus = example.focusWord.toLowerCase();
    final idx = lowerSentence.indexOf(lowerFocus);

    final List<TextSpan> spans;
    if (idx == -1) {
      spans = [TextSpan(text: example.sentence)];
    } else {
      final before = example.sentence.substring(0, idx);
      final match =
          example.sentence.substring(idx, idx + example.focusWord.length);
      final after =
          example.sentence.substring(idx + example.focusWord.length);
      spans = [
        if (before.isNotEmpty) TextSpan(text: before),
        TextSpan(
          text: match,
          style: TextStyle(
            color: accentColor,
            backgroundColor: accentColor.withAlpha(32),
            fontWeight: FontWeight.w900,
          ),
        ),
        if (after.isNotEmpty) TextSpan(text: after),
      ];
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            example.label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
              children: spans,
            ),
          ),
        ],
      ),
    );
  }
}

class _WarmupCheckPage extends StatelessWidget {
  const _WarmupCheckPage({
    required this.answers,
    required this.onPick,
    required this.onExploreLessons,
    required this.onPlayArcade,
  });

  final Map<int, int> answers;
  final void Function(int questionIndex, int optionIndex) onPick;
  final VoidCallback onExploreLessons;
  final VoidCallback onPlayArcade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final allAnswered = answers.length == kTutorialWarmupQuestions.length;
    var correctCount = 0;
    for (var i = 0; i < kTutorialWarmupQuestions.length; i++) {
      if (answers[i] == kTutorialWarmupQuestions[i].correctIndex) {
        correctCount++;
      }
    }

    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                const Color(0xFF0891B2),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(46),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mini Warm-Up Check',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '3 quick taps to test what you just learned!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(235),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var qIndex = 0;
            qIndex < kTutorialWarmupQuestions.length;
            qIndex++) ...[
          Builder(
            builder: (context) {
              final q = kTutorialWarmupQuestions[qIndex];
              final selected = answers[qIndex];
              final answered = selected != null;
              final isCorrect = answered && selected == q.correctIndex;

              return Container(
                padding: const EdgeInsets.all(16),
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
                    Text(
                      '${qIndex + 1}. ${q.prompt}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(q.options.length, (optIndex) {
                        final isChosen = selected == optIndex;
                        final isRightOpt = optIndex == q.correctIndex;
                        Color bg = colorScheme.surfaceContainerHighest;
                        Color fg = colorScheme.onSurface;

                        if (answered) {
                          if (isRightOpt) {
                            bg = isDark
                                ? PronivaColors.successContainerDark
                                : PronivaColors.successContainerLight;
                            fg = successColor;
                          } else if (isChosen) {
                            bg = colorScheme.errorContainer;
                            fg = colorScheme.error;
                          }
                        }

                        return ChoiceChip(
                          label: Text(
                            q.options[optIndex],
                            style: TextStyle(
                              color: fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: isChosen,
                          showCheckmark: false,
                          backgroundColor: bg,
                          selectedColor: bg,
                          side: BorderSide.none,
                          onSelected: answered
                              ? null
                              : (_) => onPick(qIndex, optIndex),
                        );
                      }),
                    ),
                    if (answered) ...[
                      const SizedBox(height: 10),
                      FeedbackBanner(
                        isCorrect: isCorrect,
                        title: isCorrect ? 'You got it!' : 'Nice try!',
                        explanation: q.explanation,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        if (allAnswered) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark
                  ? PronivaColors.successContainerDark
                  : PronivaColors.successContainerLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  'Tutorial Complete! ($correctCount/3)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: successColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'You are ready to explore all 8 pronoun lessons or jump into Pronoun Arcade!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onExploreLessons,
                        child: const Text('All Lessons'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: onPlayArcade,
                        child: const Text('Play Arcade'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
