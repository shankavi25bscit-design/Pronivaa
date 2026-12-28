/// A fresh daily bonus challenge question for extra pronoun practice.
class DailyChallengeQuestion {
  const DailyChallengeQuestion({
    required this.id,
    required this.badge,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String badge;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

const List<DailyChallengeQuestion> kDailyChallengeQuestions = [
  DailyChallengeQuestion(
    id: 'dc-1',
    badge: 'Challenge 1 · Subject vs Object',
    prompt: 'Choose the best pronoun: "Between you and ___, this shortcut saves ten minutes."',
    options: ['I', 'me', 'myself', 'mine'],
    correctIndex: 1,
    explanation: 'After the preposition "between", always use the object pronoun "me".',
  ),
  DailyChallengeQuestion(
    id: 'dc-2',
    badge: 'Challenge 2 · Possessive',
    prompt: 'Choose the best pronoun: "Our notes are on the table, and ___ are in the folder."',
    options: ['their', "their's", 'theirs', 'them'],
    correctIndex: 2,
    explanation: '"theirs" stands alone to replace "their notes" and never takes an apostrophe.',
  ),
  DailyChallengeQuestion(
    id: 'dc-3',
    badge: 'Challenge 3 · Relative',
    prompt: 'Choose the best pronoun: "The mentor ___ guided our team just won an award."',
    options: ['which', 'who', 'whom', 'whose'],
    correctIndex: 1,
    explanation: 'Use "who" to refer to a person performing the action "guided".',
  ),
];
