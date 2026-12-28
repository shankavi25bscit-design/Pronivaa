/// Comparison row between a possessive determiner (before a noun) and a
/// possessive pronoun (standing alone).
class PossessivePair {
  const PossessivePair({
    required this.determiner,
    required this.pronoun,
    required this.example,
  });

  final String determiner;
  final String pronoun;
  final String example;
}

/// Everyday usage example for possessive pronouns.
class PossessivePronounExample {
  const PossessivePronounExample({
    required this.situation,
    required this.sentence,
    required this.highlightedPronoun,
    required this.tip,
  });

  final String situation;
  final String sentence;
  final String highlightedPronoun;
  final String tip;
}

/// Multiple-choice question for possessive pronoun practice.
class PossessiveQuestion {
  const PossessiveQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Interactive apostrophe-fix challenge for possessive pronouns.
class PossessiveFixItem {
  const PossessiveFixItem({
    required this.id,
    required this.incorrectSentence,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String incorrectSentence;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

const List<PossessivePair> kPossessivePairs = [
  PossessivePair(
    determiner: 'my + noun',
    pronoun: 'mine',
    example: 'That is my coffee -> That coffee is mine.',
  ),
  PossessivePair(
    determiner: 'your + noun',
    pronoun: 'yours',
    example: 'Is this your key? -> Is this key yours?',
  ),
  PossessivePair(
    determiner: 'his + noun',
    pronoun: 'his',
    example: 'That is his jacket -> That jacket is his.',
  ),
  PossessivePair(
    determiner: 'her + noun',
    pronoun: 'hers',
    example: 'This is her notebook -> This notebook is hers.',
  ),
  PossessivePair(
    determiner: 'our + noun',
    pronoun: 'ours',
    example: 'Those are our seats -> Those seats are ours.',
  ),
  PossessivePair(
    determiner: 'their + noun',
    pronoun: 'theirs',
    example: 'That is their car -> That car is theirs.',
  ),
];

const List<PossessivePronounExample> kPossessiveExamples = [
  PossessivePronounExample(
    situation: 'At a Café',
    sentence: 'I grabbed my mug, and she picked up hers.',
    highlightedPronoun: 'hers',
    tip: '"hers" replaces "her mug" and never needs an apostrophe.',
  ),
  PossessivePronounExample(
    situation: 'In Class',
    sentence: 'Your notes are neat, and mine are color-coded.',
    highlightedPronoun: 'mine',
    tip: '"mine" stands alone without repeating the noun "notes".',
  ),
  PossessivePronounExample(
    situation: 'At Home',
    sentence: 'Our garden is small, while theirs stretches to the fence.',
    highlightedPronoun: 'theirs',
    tip: '"theirs" replaces "their garden" cleanly.',
  ),
];

const List<PossessiveQuestion> kPossessiveQuestions = [
  PossessiveQuestion(
    id: 'pos-1',
    prompt: 'Choose the right word: "This laptop is ___, not yours."',
    options: ['my', 'mine', "mine's", 'me'],
    correctIndex: 1,
    explanation: '"mine" stands alone after "is" to show ownership.',
  ),
  PossessiveQuestion(
    id: 'pos-2',
    prompt: 'Choose the right word: "We brought our umbrellas; did they bring ___?"',
    options: ['their', "their's", 'theirs', 'them'],
    correctIndex: 2,
    explanation: '"theirs" replaces "their umbrellas" and has no apostrophe.',
  ),
  PossessiveQuestion(
    id: 'pos-3',
    prompt: 'Choose the right word: "Her presentation was great, and ___ was clear too."',
    options: ['our', 'ours', "our's", 'us'],
    correctIndex: 1,
    explanation: '"ours" stands alone as the subject ("our presentation").',
  ),
  PossessiveQuestion(
    id: 'pos-4',
    prompt: 'Choose the right word: "Is that blue backpack ___?"',
    options: ['your', "your's", 'yours', 'you'],
    correctIndex: 2,
    explanation: 'Possessive pronouns like "yours" never take an apostrophe.',
  ),
];

const List<PossessiveFixItem> kPossessiveFixItems = [
  PossessiveFixItem(
    id: 'pfix-1',
    incorrectSentence: "That window seat is your's.",
    options: ['your', 'yours', "you're"],
    correctIndex: 1,
    explanation: 'Write "yours" without an apostrophe.',
  ),
  PossessiveFixItem(
    id: 'pfix-2',
    incorrectSentence: "The green folder on the desk is her's.",
    options: ['hers', 'her', "she's"],
    correctIndex: 0,
    explanation: 'Possessive "hers" never uses an apostrophe.',
  ),
  PossessiveFixItem(
    id: 'pfix-3',
    incorrectSentence: "The winning science poster is our's.",
    options: ['our', 'us', 'ours'],
    correctIndex: 2,
    explanation: 'Use "ours" without an apostrophe to stand alone.',
  ),
];
