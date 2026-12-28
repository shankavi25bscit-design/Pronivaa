import 'package:flutter/material.dart';

import '../models/game_score.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'game_play_screen.dart';

/// Hub for Proniva's Pronoun Arcade mini-games, XP level progress, and top scores.
class PronounGameScreen extends StatelessWidget {
  const PronounGameScreen({
    super.key,
    required this.appState,
  });

  final AppState appState;

  IconData _iconForMode(GameModeKind mode) {
    switch (mode) {
      case GameModeKind.typeMatcher:
        return Icons.category_outlined;
      case GameModeKind.fixItFast:
        return Icons.bolt_rounded;
      case GameModeKind.wordHunt:
        return Icons.search_rounded;
    }
  }

  Color _accentForMode(BuildContext context, GameModeKind mode) {
    final scheme = Theme.of(context).colorScheme;
    switch (mode) {
      case GameModeKind.typeMatcher:
        return scheme.primary;
      case GameModeKind.fixItFast:
        return const Color(0xFFD97706);
      case GameModeKind.wordHunt:
        return const Color(0xFF1F7A4D);
    }
  }

  void _launchGame(BuildContext context, GameModeKind mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GamePlayScreen(
          appState: appState,
          mode: mode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final xp = appState.totalGameXp;
        final level = appState.playerLevel;
        final xpIntoLevel = xp % 100;
        final topScores = appState.topGameScores;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pronoun Arcade'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.tertiary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.onPrimary.withAlpha(42),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.sports_esports_rounded,
                            color: colorScheme.onPrimary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Level $level · ${appState.playerRankTitle}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '$xp total XP · ${appState.gameScores.length} game${appState.gameScores.length == 1 ? '' : 's'} played',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onPrimary.withAlpha(225),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Next level progress',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimary.withAlpha(225),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$xpIntoLevel / 100 XP',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: appState.xpProgressToNextLevel,
                        minHeight: 8,
                        backgroundColor: colorScheme.onPrimary.withAlpha(55),
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Choose a Mini-Game',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (final mode in GameModeKind.values) ...[
                _GameModeCard(
                  mode: mode,
                  icon: _iconForMode(mode),
                  accentColor: _accentForMode(context, mode),
                  bestScore: appState.highScoreForGame(mode),
                  onPlay: () => _launchGame(context, mode),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 14),
              Text(
                'Personal Top Scores',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (topScores.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        color: isDark
                            ? PronivaColors.hintDark
                            : PronivaColors.hintLight,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No high scores yet. Play any mini-game above to climb the board!',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withAlpha(140),
                    ),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < topScores.length; i++) ...[
                        _LeaderboardRow(
                          rank: i + 1,
                          record: topScores[i],
                          icon: _iconForMode(topScores[i].mode),
                          accentColor:
                              _accentForMode(context, topScores[i].mode),
                        ),
                        if (i != topScores.length - 1)
                          const Divider(height: 12),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _GameModeCard extends StatelessWidget {
  const _GameModeCard({
    required this.mode,
    required this.icon,
    required this.accentColor,
    required this.bestScore,
    required this.onPlay,
  });

  final GameModeKind mode;
  final IconData icon;
  final Color accentColor;
  final int bestScore;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      mode.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(24),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Best: $bestScore',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPlay,
              style: FilledButton.styleFrom(backgroundColor: accentColor),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text('Play ${mode.title}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({
    required this.rank,
    required this.record,
    required this.icon,
    required this.accentColor,
  });

  final int rank;
  final GameScoreRecord record;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#$rank',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: rank == 1 ? accentColor : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.mode.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${record.accuracyPercent}% accuracy · Combo x${record.bestCombo}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${record.score} pts',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
