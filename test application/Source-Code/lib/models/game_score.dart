/// The three mini-games inside Proniva's Pronoun Arcade.
enum GameModeKind {
  typeMatcher('Type Matcher', 'Spot which pronoun type fits the highlighted word'),
  fixItFast('Fix It Fast', 'Pick the right pronoun before losing your 3 hearts'),
  wordHunt('Word Hunt', 'Tap every pronoun hidden inside each sentence');

  const GameModeKind(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

/// A round item for Type Matcher or Fix It Fast.
class GameChoiceRound {
  const GameChoiceRound({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.tip,
    this.highlightedWord,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String tip;

  /// Optional word highlighted in Type Matcher sentences.
  final String? highlightedWord;
}

/// A sentence puzzle for Word Hunt where players tap every pronoun token.
class WordHuntRound {
  const WordHuntRound({
    required this.id,
    required this.tokens,
    required this.pronounIndices,
    required this.tip,
  });

  final String id;
  final List<String> tokens;
  final Set<int> pronounIndices;
  final String tip;
}

/// A saved score entry persisted offline for high scores and XP tracking.
class GameScoreRecord {
  const GameScoreRecord({
    required this.id,
    required this.mode,
    required this.score,
    required this.bestCombo,
    required this.accuracyPercent,
    required this.roundsPlayed,
    required this.playedAt,
  });

  final String id;
  final GameModeKind mode;
  final int score;
  final int bestCombo;
  final int accuracyPercent;
  final int roundsPlayed;
  final DateTime playedAt;

  /// XP earned from this game run (base participation + score + combo bonus).
  int get xpEarned => (score ~/ 2) + (bestCombo * 5) + 10;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.name,
      'score': score,
      'bestCombo': bestCombo,
      'accuracyPercent': accuracyPercent,
      'roundsPlayed': roundsPlayed,
      'playedAt': playedAt.toIso8601String(),
    };
  }

  factory GameScoreRecord.fromJson(Map<String, dynamic> json) {
    final rawMode = json['mode'] as String?;
    final mode = GameModeKind.values.firstWhere(
      (m) => m.name == rawMode,
      orElse: () => GameModeKind.typeMatcher,
    );
    final rawDate = json['playedAt'] as String?;
    return GameScoreRecord(
      id: json['id'] as String? ?? '',
      mode: mode,
      score: (json['score'] as num?)?.toInt() ?? 0,
      bestCombo: (json['bestCombo'] as num?)?.toInt() ?? 0,
      accuracyPercent: (json['accuracyPercent'] as num?)?.toInt() ?? 0,
      roundsPlayed: (json['roundsPlayed'] as num?)?.toInt() ?? 0,
      playedAt: rawDate != null
          ? DateTime.tryParse(rawDate) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Human-readable rank title for a given player level.
String rankTitleForLevel(int level) {
  if (level <= 1) return 'Word Starter';
  if (level == 2) return 'Pronoun Explorer';
  if (level == 3) return 'Grammar Builder';
  if (level == 4) return 'Sentence Star';
  return 'Pronoun Master';
}
