/// A simple, jargon-free grammar lesson for Beginner Learning Mode.
class BeginnerLesson {
  const BeginnerLesson({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.simpleRule,
    required this.longSentence,
    required this.easySentence,
    required this.pronounUsed,
    required this.everydayTip,
  });

  final String id;
  final int stepNumber;
  final String title;
  final String simpleRule;
  final String longSentence;
  final String easySentence;
  final String pronounUsed;
  final String everydayTip;
}

class BeginnerQuickCheck {
  const BeginnerQuickCheck({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.encouragement,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String encouragement;
}

const List<BeginnerLesson> kBeginnerLessons = [
  BeginnerLesson(
    id: 'beg-1',
    stepNumber: 1,
    title: 'Replacing Names (Doers)',
    simpleRule:
        'Use I, he, she, it, we, or they instead of repeating a person\'s or thing\'s name.',
    longSentence: 'Rohan is tired because Rohan worked late.',
    easySentence: 'Rohan is tired because he worked late.',
    pronounUsed: 'he',
    everydayTip: 'Use "he" for a boy/man, "she" for a girl/woman, and "they" for 2+ people.',
  ),
  BeginnerLesson(
    id: 'beg-2',
    stepNumber: 2,
    title: 'Receiving an Action',
    simpleRule:
        'After an action word (like "called", "helped", or "gave") or words like "to" and "for", use me, him, her, us, or them.',
    longSentence: 'Please call Maya and me when you arrive.',
    easySentence: 'Please call us when you arrive.',
    pronounUsed: 'us',
    everydayTip: 'Tip: Say "Call me" (not "Call I") when you are receiving the call.',
  ),
  BeginnerLesson(
    id: 'beg-3',
    stepNumber: 3,
    title: 'Showing Ownership',
    simpleRule:
        'Use mine, yours, his, hers, ours, or theirs when something belongs to someone.',
    longSentence: 'This blue umbrella is my umbrella.',
    easySentence: 'This blue umbrella is mine.',
    pronounUsed: 'mine',
    everydayTip: 'Never add an apostrophe (\') to yours, hers, ours, or theirs.',
  ),
  BeginnerLesson(
    id: 'beg-4',
    stepNumber: 4,
    title: 'Pointing Things Out',
    simpleRule:
        'Use "this" (1) and "these" (2+) for things close to you. Use "that" (1) and "those" (2+) for things far away.',
    longSentence: 'Look at the apples right here in my hand.',
    easySentence: 'Look at these!',
    pronounUsed: 'these',
    everydayTip: 'Near = this / these. Far = that / those.',
  ),
];

const List<BeginnerQuickCheck> kBeginnerQuickChecks = [
  BeginnerQuickCheck(
    id: 'bqc-1',
    question: 'Which word replaces "Sara" in "Sara loves coffee"?',
    options: ['She', 'Her', 'Hers'],
    correctIndex: 0,
    encouragement: 'Great! "She" does the action "loves".',
  ),
  BeginnerQuickCheck(
    id: 'bqc-2',
    question: 'Pick the easy way to say "That bag belongs to you":',
    options: ['That bag is your.', 'That bag is yours.', 'That bag is you.'],
    correctIndex: 1,
    encouragement: 'Nice job! "yours" shows ownership cleanly.',
  ),
];
