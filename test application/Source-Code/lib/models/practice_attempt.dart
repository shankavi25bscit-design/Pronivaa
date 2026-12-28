/// Identifies how a learner practiced a pronoun topic.
enum PracticeMode {
  quiz,
  guidedPractice,
  dailyExercise,
  game,
  conversation,
  sentenceCorrection,
}

/// A saved quiz result or guided everyday-sentence practice session.
class PracticeAttempt {
  const PracticeAttempt({
    required this.id,
    required this.topicId,
    required this.topicTitle,
    required this.mode,
    required this.score,
    required this.totalQuestions,
    required this.confidenceRating,
    required this.practiceNote,
    required this.completedAt,
  });

  final String id;
  final String topicId;
  final String topicTitle;
  final PracticeMode mode;
  final int score;
  final int totalQuestions;
  final int confidenceRating;
  final String practiceNote;
  final DateTime completedAt;

  /// Returns quiz/daily/game/conversation/correction accuracy between 0.0 and 1.0.
  double get normalizedMastery {
    if ((mode == PracticeMode.quiz ||
            mode == PracticeMode.dailyExercise ||
            mode == PracticeMode.game ||
            mode == PracticeMode.conversation ||
            mode == PracticeMode.sentenceCorrection) &&
        totalQuestions > 0) {
      return (score / totalQuestions).clamp(0.0, 1.0);
    }
    return (confidenceRating / 5.0).clamp(0.0, 1.0);
  }

  /// Rounded percentage label (0–100) for display.
  int get percentage => (normalizedMastery * 100).round();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'topicTitle': topicTitle,
      'mode': mode.name,
      'score': score,
      'totalQuestions': totalQuestions,
      'confidenceRating': confidenceRating,
      'practiceNote': practiceNote,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory PracticeAttempt.fromJson(Map<String, dynamic> json) {
    final rawMode = json['mode'] as String?;
    final mode = PracticeMode.values.firstWhere(
      (m) => m.name == rawMode,
      orElse: () => PracticeMode.quiz,
    );
    final rawDate = json['completedAt'] as String?;
    return PracticeAttempt(
      id: json['id'] as String? ?? '',
      topicId: json['topicId'] as String? ?? '',
      topicTitle: json['topicTitle'] as String? ?? 'Pronoun Practice',
      mode: mode,
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      confidenceRating: (json['confidenceRating'] as num?)?.toInt() ?? 3,
      practiceNote: json['practiceNote'] as String? ?? '',
      completedAt: rawDate != null
          ? DateTime.tryParse(rawDate) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
