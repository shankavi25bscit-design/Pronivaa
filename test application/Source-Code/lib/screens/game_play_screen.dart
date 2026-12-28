import 'package:flutter/material.dart';

import '../data/pronoun_game_data.dart';
import '../models/game_score.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_banner.dart';

/// Interactive mini-game arena with hearts, combo multipliers, live scoring,
/// and instant feedback for Type Matcher, Fix It Fast, and Word Hunt.
class GamePlayScreen extends StatefulWidget {
  const GamePlayScreen({
    super.key,
    required this.appState,
    required this.mode,
    this.seed,
  });

  final AppState appState;
  final GameModeKind mode;
  final int? seed;

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  static const int _maxLives = 3;

  late final List<GameChoiceRound> _choiceRounds;
  late final List<WordHuntRound> _wordHuntRounds;

  int _roundIndex = 0;
  int _lives = _maxLives;
  int _score = 0;
  int _combo = 0;
  int _bestCombo = 0;
  int _correctRounds = 0;

  // Choice game state
  int? _selectedOption;
  bool _roundResolved = false;
  int _lastPointsDelta = 0;
  bool _lastRoundSuccess = false;

  // Word Hunt state
  final Set<int> _selectedTokenIndices = {};

  // End state
  bool _isFinished = false;
  bool _isSaving = false;
  bool _isNewHighScore = false;
  GameScoreRecord? _savedRecord;

  @override
  void initState() {
    super.initState();
    if (widget.mode == GameModeKind.wordHunt) {
      _choiceRounds = const [];
      _wordHuntRounds = buildWordHuntRounds(count: 5, seed: widget.seed);
    } else {
      _choiceRounds = buildChoiceRounds(widget.mode, count: 6, seed: widget.seed);
      _wordHuntRounds = const [];
    }
  }

  int get _totalRounds => widget.mode == GameModeKind.wordHunt
      ? _wordHuntRounds.length
      : _choiceRounds.length;

  void _pickChoice(int index) {
    if (_roundResolved) return;
    final round = _choiceRounds[_roundIndex];
    final correct = index == round.correctIndex;

    setState(() {
      _selectedOption = index;
      _roundResolved = true;
      _lastRoundSuccess = correct;
      if (correct) {
        _combo++;
        if (_combo > _bestCombo) _bestCombo = _combo;
        _correctRounds++;
        final earned = 10 + (_combo >= 2 ? (_combo - 1) * 5 : 0);
        _score += earned;
        _lastPointsDelta = earned;
      } else {
        _combo = 0;
        _lives = (_lives - 1).clamp(0, _maxLives);
        _lastPointsDelta = 0;
      }
    });
  }

  void _toggleToken(int index) {
    if (_roundResolved) return;
    setState(() {
      if (_selectedTokenIndices.contains(index)) {
        _selectedTokenIndices.remove(index);
      } else {
        _selectedTokenIndices.add(index);
      }
    });
  }

  void _checkWordHunt() {
    if (_roundResolved) return;
    final round = _wordHuntRounds[_roundIndex];
    final foundCount = _selectedTokenIndices
        .where((i) => round.pronounIndices.contains(i))
        .length;
    final wrongCount = _selectedTokenIndices
        .where((i) => !round.pronounIndices.contains(i))
        .length;
    final perfect =
        foundCount == round.pronounIndices.length && wrongCount == 0;

    setState(() {
      _roundResolved = true;
      _lastRoundSuccess = perfect;
      if (perfect) {
        _combo++;
        if (_combo > _bestCombo) _bestCombo = _combo;
        _correctRounds++;
        final earned = (foundCount * 10) + (_combo >= 2 ? 10 : 0);
        _score += earned;
        _lastPointsDelta = earned;
      } else {
        _combo = 0;
        final net = (foundCount * 5 - wrongCount * 3).clamp(0, 50);
        _score += net;
        _lastPointsDelta = net;
        _lives = (_lives - 1).clamp(0, _maxLives);
      }
    });
  }

  Future<void> _advanceOrFinish() async {
    final roundsCompleted = _roundIndex + 1;
    final shouldEnd = _lives <= 0 || roundsCompleted >= _totalRounds;

    if (!shouldEnd) {
      setState(() {
        _roundIndex++;
        _selectedOption = null;
        _selectedTokenIndices.clear();
        _roundResolved = false;
        _lastPointsDelta = 0;
      });
      return;
    }

    setState(() => _isSaving = true);
    final accuracy =
        roundsCompleted > 0 ? ((_correctRounds / roundsCompleted) * 100).round() : 0;
    final record = GameScoreRecord(
      id: 'score-${DateTime.now().microsecondsSinceEpoch}',
      mode: widget.mode,
      score: _score,
      bestCombo: _bestCombo,
      accuracyPercent: accuracy,
      roundsPlayed: roundsCompleted,
      playedAt: DateTime.now(),
    );

    final isNewBest = await widget.appState.recordGameScore(record);
    if (!mounted) return;
    setState(() {
      _savedRecord = record;
      _isNewHighScore = isNewBest;
      _isFinished = true;
      _isSaving = false;
    });
  }

  void _playAgain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GamePlayScreen(
          appState: widget.appState,
          mode: widget.mode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.mode.title)),
      body: _isFinished
          ? _buildSummary(context)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _buildHud(context),
                const SizedBox(height: 16),
                if (widget.mode == GameModeKind.wordHunt)
                  _buildWordHuntRound(context)
                else
                  _buildChoiceRound(context),
              ],
            ),
    );
  }

  Widget _buildHud(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Row(
        children: [
          Row(
            children: List.generate(_maxLives, (index) {
              final alive = index < _lives;
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: alive ? colorScheme.error : colorScheme.outlineVariant,
                  size: 20,
                ),
              );
            }),
          ),
          const Spacer(),
          if (_combo >= 2) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isDark
                    ? PronivaColors.hintContainerDark
                    : PronivaColors.hintContainerLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'x$_combo combo',
                style: theme.textTheme.labelSmall?.copyWith(
                  color:
                      isDark ? PronivaColors.hintDark : PronivaColors.hintLight,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            '$_score pts',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceRound(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final round = _choiceRounds[_roundIndex];
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Round ${_roundIndex + 1} of $_totalRounds',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_roundIndex + (_roundResolved ? 1 : 0)) / _totalRounds,
            minHeight: 7,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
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
              if (round.highlightedWord != null) ...[
                Text(
                  'Which type of pronoun is highlighted?',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _HighlightedSentence(
                  sentence: round.prompt,
                  target: round.highlightedWord!,
                ),
              ] else
                Text(
                  round.prompt,
                  style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < round.options.length; i++) ...[
          Builder(
            builder: (context) {
              final selected = _selectedOption == i;
              final isCorrect = i == round.correctIndex;
              Color bgColor = colorScheme.surface;
              Color borderColor = colorScheme.outlineVariant;
              IconData? icon;
              Color? iconColor;

              if (_roundResolved) {
                if (isCorrect) {
                  bgColor = isDark
                      ? PronivaColors.successContainerDark
                      : PronivaColors.successContainerLight;
                  borderColor = successColor;
                  icon = Icons.check_circle_rounded;
                  iconColor = successColor;
                } else if (selected) {
                  bgColor = colorScheme.errorContainer;
                  borderColor = colorScheme.error;
                  icon = Icons.cancel_rounded;
                  iconColor = colorScheme.error;
                }
              }

              return Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: _roundResolved ? null : () => _pickChoice(i),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: borderColor,
                        width: _roundResolved && (isCorrect || selected)
                            ? 2
                            : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            round.options[i],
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
        if (_roundResolved) ...[
          const SizedBox(height: 6),
          FeedbackBanner(
            isCorrect: _lastRoundSuccess,
            title: _lastRoundSuccess
                ? 'Awesome! +$_lastPointsDelta pts'
                : (_lives <= 0 ? 'Out of hearts!' : 'Missed that one'),
            explanation: round.tip,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSaving ? null : _advanceOrFinish,
              child: Text(
                (_lives <= 0 || _roundIndex >= _totalRounds - 1)
                    ? 'See Final Score'
                    : 'Next Round',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWordHuntRound(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final round = _wordHuntRounds[_roundIndex];
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Puzzle ${_roundIndex + 1} of $_totalRounds · Find ${round.pronounIndices.length} pronouns',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_roundIndex + (_roundResolved ? 1 : 0)) / _totalRounds,
            minHeight: 7,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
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
              Text(
                'Tap every pronoun in the sentence:',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: List.generate(round.tokens.length, (i) {
                  final selected = _selectedTokenIndices.contains(i);
                  final isPronoun = round.pronounIndices.contains(i);

                  Color bgColor = selected
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest;
                  Color fgColor = selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface;
                  BorderSide side = selected
                      ? BorderSide(color: colorScheme.primary, width: 1.5)
                      : BorderSide.none;

                  if (_roundResolved) {
                    if (isPronoun && selected) {
                      bgColor = isDark
                          ? PronivaColors.successContainerDark
                          : PronivaColors.successContainerLight;
                      fgColor = successColor;
                      side = BorderSide(color: successColor, width: 1.5);
                    } else if (isPronoun && !selected) {
                      bgColor = isDark
                          ? PronivaColors.hintContainerDark
                          : PronivaColors.hintContainerLight;
                      fgColor = isDark
                          ? PronivaColors.hintDark
                          : PronivaColors.hintLight;
                      side = BorderSide(color: fgColor, width: 1.5);
                    } else if (!isPronoun && selected) {
                      bgColor = colorScheme.errorContainer;
                      fgColor = colorScheme.error;
                      side = BorderSide(color: colorScheme.error, width: 1.5);
                    }
                  }

                  return FilterChip(
                    label: Text(
                      round.tokens[i],
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: fgColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    backgroundColor: bgColor,
                    selectedColor: bgColor,
                    side: side,
                    onSelected:
                        _roundResolved ? null : (_) => _toggleToken(i),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_roundResolved)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed:
                  _selectedTokenIndices.isEmpty ? null : _checkWordHunt,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                'Check Words (${_selectedTokenIndices.length} selected)',
              ),
            ),
          )
        else ...[
          FeedbackBanner(
            isCorrect: _lastRoundSuccess,
            title: _lastRoundSuccess
                ? 'Found them all! +$_lastPointsDelta pts'
                : 'Partial match (+$_lastPointsDelta pts)',
            explanation: round.tip,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSaving ? null : _advanceOrFinish,
              child: Text(
                (_lives <= 0 || _roundIndex >= _totalRounds - 1)
                    ? 'See Final Score'
                    : 'Next Puzzle',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final record = _savedRecord!;
    final successColor =
        isDark ? PronivaColors.successDark : PronivaColors.successLight;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _lives > 0
                    ? (isDark
                        ? PronivaColors.successContainerDark
                        : PronivaColors.successContainerLight)
                    : (isDark
                        ? PronivaColors.hintContainerDark
                        : PronivaColors.hintContainerLight),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _lives > 0
                    ? Icons.emoji_events_rounded
                    : Icons.replay_circle_filled_rounded,
                size: 50,
                color: _lives > 0
                    ? successColor
                    : (isDark
                        ? PronivaColors.hintDark
                        : PronivaColors.hintLight),
              ),
            ),
            const SizedBox(height: 16),
            if (_isNewHighScore) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? PronivaColors.hintContainerDark
                      : PronivaColors.hintContainerLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'NEW HIGH SCORE!',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? PronivaColors.hintDark
                        : PronivaColors.hintLight,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              _lives > 0 ? 'Round Complete!' : 'Good Effort!',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'You scored ${record.score} points and earned +${record.xpEarned} XP.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colorScheme.outlineVariant.withAlpha(140),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ScoreStat(label: 'Score', value: '${record.score}'),
                  ),
                  Expanded(
                    child: _ScoreStat(
                      label: 'Best Combo',
                      value: 'x${record.bestCombo}',
                    ),
                  ),
                  Expanded(
                    child: _ScoreStat(
                      label: 'Accuracy',
                      value: '${record.accuracyPercent}%',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _playAgain,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Play Again'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Arcade'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedSentence extends StatelessWidget {
  const _HighlightedSentence({
    required this.sentence,
    required this.target,
  });

  final String sentence;
  final String target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final index = sentence.toLowerCase().indexOf(target.toLowerCase());

    if (index == -1) {
      return Text(sentence, style: theme.textTheme.titleLarge);
    }

    final before = sentence.substring(0, index);
    final match = sentence.substring(index, index + target.length);
    final after = sentence.substring(index + target.length);

    return Text.rich(
      TextSpan(
        style: theme.textTheme.titleLarge?.copyWith(height: 1.4),
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: match,
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              backgroundColor: colorScheme.primaryContainer,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  const _ScoreStat({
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
