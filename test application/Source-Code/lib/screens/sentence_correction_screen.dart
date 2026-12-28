import 'package:flutter/material.dart';

import '../data/sentence_corrections_data.dart';
import '../models/practice_attempt.dart';
import '../models/sentence_correction.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

class _CorrectionResult {
  const _CorrectionResult({
    required this.item,
    required this.foundOnFirstTry,
    required this.pickedRightFix,
  });

  final SentenceCorrectionItem item;
  final bool foundOnFirstTry;
  final bool pickedRightFix;

  bool get isCleanFix => foundOnFirstTry && pickedRightFix;
}

/// Interactive two-step Sentence Correction activity:
/// 1) Tap the pronoun mistake inside the sentence.
/// 2) Pick the correct replacement and review the Before -> After fix.
class SentenceCorrectionScreen extends StatefulWidget {
  const SentenceCorrectionScreen({
    super.key,
    required this.appState,
    this.customItems,
    this.seed,
  });

  final AppState appState;
  final List<SentenceCorrectionItem>? customItems;
  final int? seed;

  @override
  State<SentenceCorrectionScreen> createState() =>
      _SentenceCorrectionScreenState();
}

class _SentenceCorrectionScreenState extends State<SentenceCorrectionScreen> {
  late final List<SentenceCorrectionItem> _items;
  int _index = 0;

  // Step 1: Identify mistake token
  final Set<int> _wrongTaps = {};
  bool _mistakeFound = false;
  bool _showHint = false;

  // Step 2: Pick replacement
  int? _selectedOptionIndex;
  bool _isFixed = false;

  // Tracking
  int _cleanScore = 0;
  final List<_CorrectionResult> _results = [];
  bool _isCompleted = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _items = widget.customItems ??
        buildSentenceCorrectionSet(count: 6, seed: widget.seed);
  }

  SentenceCorrectionItem get _current => _items[_index];

  void _onTokenTap(int tokenIndex) {
    if (_mistakeFound) return;
    setState(() {
      if (tokenIndex == _current.mistakeIndex) {
        _mistakeFound = true;
      } else {
        _wrongTaps.add(tokenIndex);
      }
    });
  }

  void _onOptionTap(int optionIndex) {
    if (!_mistakeFound || _isFixed) return;
    final rightFix = optionIndex == _current.correctOptionIndex;
    final firstTry = _wrongTaps.isEmpty;

    setState(() {
      _selectedOptionIndex = optionIndex;
      _isFixed = true;
      if (rightFix) {
        _cleanScore++;
      }
      _results.add(
        _CorrectionResult(
          item: _current,
          foundOnFirstTry: firstTry,
          pickedRightFix: rightFix,
        ),
      );
    });
  }

  Future<void> _nextOrFinish() async {
    final isLast = _index >= _items.length - 1;
    if (!isLast) {
      setState(() {
        _index++;
        _wrongTaps.clear();
        _mistakeFound = false;
        _showHint = false;
        _selectedOptionIndex = null;
        _isFixed = false;
      });
      return;
    }

    setState(() => _isSaving = true);
    final attempt = PracticeAttempt(
      id: 'fix-${DateTime.now().microsecondsSinceEpoch}',
      topicId: 'sentence-correction',
      topicTitle: 'Sentence Correction',
      mode: PracticeMode.sentenceCorrection,
      score: _cleanScore,
      totalQuestions: _items.length,
      confidenceRating: _cleanScore == _items.length ? 5 : 4,
      practiceNote:
          'Fixed $_cleanScore/${_items.length} sentences cleanly',
      completedAt: DateTime.now(),
    );
    await widget.appState.recordAttempt(attempt);
    if (!mounted) return;
    setState(() {
      _isCompleted = true;
      _isSaving = false;
    });
  }

  void _restart({List<SentenceCorrectionItem>? onlyItems}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SentenceCorrectionScreen(
          appState: widget.appState,
          customItems: onlyItems,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sentence Correction')),
      body: _isCompleted ? _buildSummary(context) : _buildRound(context),
    );
  }

  Widget _buildRound(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final item = _current;
    final total = _items.length;
    final progress = (_index + (_isFixed ? 1 : (_mistakeFound ? 0.5 : 0))) / total;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final hintColor =
        isDark ? PronivaColors.hintDark : PronivaColors.hintLight;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sentence ${_index + 1} of $total',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Fixed: $_cleanScore',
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
            borderRadius: BorderRadius.circular(22),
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
                      '${item.context} · ${item.pronounType}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!_mistakeFound)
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
                _mistakeFound
                    ? 'Great catch! Now pick the correct word:'
                    : 'Step 1: Tap the pronoun mistake in this sentence',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: _mistakeFound ? successColor : colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: List.generate(item.tokens.length, (i) {
                  final isMistake = i == item.mistakeIndex;
                  final wasWrongTap = _wrongTaps.contains(i);

                  Color bg = colorScheme.surfaceContainerHighest;
                  Color fg = colorScheme.onSurface;
                  BorderSide side = BorderSide.none;

                  if (_mistakeFound && isMistake) {
                    if (_isFixed) {
                      bg = isDark
                          ? PronivaColors.successContainerDark
                          : PronivaColors.successContainerLight;
                      fg = successColor;
                      side = BorderSide(color: successColor, width: 1.6);
                    } else {
                      bg = colorScheme.errorContainer;
                      fg = colorScheme.error;
                      side = BorderSide(color: colorScheme.error, width: 1.6);
                    }
                  } else if (wasWrongTap) {
                    bg = isDark
                        ? PronivaColors.hintContainerDark
                        : PronivaColors.hintContainerLight;
                    fg = hintColor;
                    side = BorderSide(color: hintColor, width: 1.2);
                  }

                  final displayText = (_isFixed && isMistake)
                      ? _fixedDisplayToken(item)
                      : item.tokens[i];

                  return ActionChip(
                    label: Text(
                      displayText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                        decoration: (_mistakeFound && isMistake && !_isFixed)
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    backgroundColor: bg,
                    side: side,
                    onPressed: _mistakeFound ? null : () => _onTokenTap(i),
                  );
                }),
              ),
              if (_showHint && !_mistakeFound) ...[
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
                  child: Text(
                    'Hint: ${item.hint}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (!_mistakeFound && _wrongTaps.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Not that word — look closely at the pronouns in the sentence!',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: hintColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_mistakeFound) ...[
          const SizedBox(height: 18),
          Text(
            'Step 2: Replace "${item.mistakeWord}" with:',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < item.options.length; i++) ...[
            Builder(
              builder: (context) {
                final selected = _selectedOptionIndex == i;
                final isCorrect = i == item.correctOptionIndex;
                Color bg = colorScheme.surface;
                Color border = colorScheme.outlineVariant;
                IconData? icon;
                Color? iconColor;

                if (_isFixed) {
                  if (isCorrect) {
                    bg = isDark
                        ? PronivaColors.successContainerDark
                        : PronivaColors.successContainerLight;
                    border = successColor;
                    icon = Icons.check_circle_rounded;
                    iconColor = successColor;
                  } else if (selected) {
                    bg = colorScheme.errorContainer;
                    border = colorScheme.error;
                    icon = Icons.cancel_rounded;
                    iconColor = colorScheme.error;
                  }
                }

                return Material(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _isFixed ? null : () => _onOptionTap(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: border,
                          width: _isFixed && (isCorrect || selected) ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.options[i],
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (icon != null) Icon(icon, color: iconColor),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
        if (_isFixed) ...[
          const SizedBox(height: 4),
          FeedbackBanner(
            isCorrect: _selectedOptionIndex == item.correctOptionIndex,
            title: _selectedOptionIndex == item.correctOptionIndex
                ? 'Corrected cleanly!'
                : 'Here is the right fix:',
            explanation:
                '${item.explanation}\n\nCorrected: "${item.correctedSentence}"',
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _nextOrFinish,
              icon: Icon(
                _index >= _items.length - 1
                    ? Icons.fact_check_outlined
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(
                _index >= _items.length - 1
                    ? 'Finish & Review Fixes'
                    : 'Next Sentence',
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _fixedDisplayToken(SentenceCorrectionItem item) {
    final original = item.tokens[item.mistakeIndex];
    final trailingPunct = RegExp(r'[.,!?]+$').stringMatch(original) ?? '';
    final replacement = item.correctReplacement;
    return trailingPunct.isNotEmpty && !replacement.endsWith(trailingPunct)
        ? '$replacement$trailingPunct'
        : replacement;
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;
    final total = _items.length;
    final pct = total > 0 ? ((_cleanScore / total) * 100).round() : 0;
    final missed = [
      for (final r in _results)
        if (!r.pickedRightFix) r.item,
    ];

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
                  Icons.spellcheck_rounded,
                  size: 42,
                  color: successColor,
                ),
              ),
              const SizedBox(height: 14),
              Text('Corrections Complete!', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'You corrected $_cleanScore of $total sentences accurately ($pct%).',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (missed.isNotEmpty) ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _restart(onlyItems: missed),
              icon: const Icon(Icons.replay_rounded),
              label: Text('Retry Missed (${missed.length})'),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _restart(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('New Set'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Before & After Review',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (final result in _results) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: (result.pickedRightFix ? successColor : colorScheme.error)
                    .withAlpha(110),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.item.pronounType.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.item.originalSentence,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.error,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result.item.correctedSentence,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: successColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.item.explanation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
