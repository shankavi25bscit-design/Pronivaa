/// Format of a daily pronoun practice exercise.
enum DailyExerciseKind {
  fixSentence('Grammar Fix'),
  chooseInContext('Everyday Dialogue'),
  communicationPrompt('Write & Communicate');

  const DailyExerciseKind(this.label);

  final String label;
}

/// A single short exercise focused on practical grammar and communication.
class DailyExercise {
  const DailyExercise({
    required this.id,
    required this.title,
    required this.situation,
    required this.kind,
    required this.topicId,
    required this.prompt,
    required this.explanation,
    required this.communicationTip,
    this.options = const [],
    this.correctIndex = 0,
    this.targetPronouns = const [],
    this.sampleAnswer = '',
  });

  final String id;
  final String title;
  final String situation;
  final DailyExerciseKind kind;
  final String topicId;
  final String prompt;
  final String explanation;
  final String communicationTip;

  /// Multiple-choice options for `fixSentence` and `chooseInContext` exercises.
  final List<String> options;
  final int correctIndex;

  /// Target pronouns checked live for `communicationPrompt` exercises.
  final List<String> targetPronouns;
  final String sampleAnswer;

  bool get isMultipleChoice => kind != DailyExerciseKind.communicationPrompt;
}

/// A themed 3-exercise daily workout pairing grammar accuracy and communication.
class DailyPracticeSet {
  const DailyPracticeSet({
    required this.dayNumber,
    required this.themeTitle,
    required this.focusSummary,
    required this.exercises,
  });

  final int dayNumber;
  final String themeTitle;
  final String focusSummary;
  final List<DailyExercise> exercises;
}
