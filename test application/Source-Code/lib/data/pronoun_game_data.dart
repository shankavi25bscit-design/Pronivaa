import 'dart:math';

import '../models/game_score.dart';

/// 12 rounds for Type Matcher spanning all 8 pronoun types.
const List<GameChoiceRound> kTypeMatcherRounds = [
  GameChoiceRound(
    id: 'tm-1',
    prompt: 'She baked a warm apple pie for dinner.',
    highlightedWord: 'She',
    options: ['Personal', 'Possessive', 'Reflexive', 'Demonstrative'],
    correctIndex: 0,
    tip: '"She" replaces a person\'s name as the subject of the sentence.',
  ),
  GameChoiceRound(
    id: 'tm-2',
    prompt: 'That red bicycle outside the gate is mine.',
    highlightedWord: 'mine',
    options: ['Personal', 'Possessive', 'Relative', 'Interrogative'],
    correctIndex: 1,
    tip: '"mine" shows ownership and stands alone without a noun.',
  ),
  GameChoiceRound(
    id: 'tm-3',
    prompt: 'He taught himself how to fold paper cranes.',
    highlightedWord: 'himself',
    options: ['Indefinite', 'Reciprocal', 'Reflexive', 'Possessive'],
    correctIndex: 2,
    tip: 'Words ending in "-self" or "-selves" point back to the subject.',
  ),
  GameChoiceRound(
    id: 'tm-4',
    prompt: 'Those look like freshly picked strawberries.',
    highlightedWord: 'Those',
    options: ['Demonstrative', 'Interrogative', 'Personal', 'Relative'],
    correctIndex: 0,
    tip: '"Those" points out plural items that are farther away.',
  ),
  GameChoiceRound(
    id: 'tm-5',
    prompt: 'Whose notebook was left on the front bench?',
    highlightedWord: 'Whose',
    options: ['Relative', 'Possessive', 'Interrogative', 'Indefinite'],
    correctIndex: 2,
    tip: '"Whose" starts a question asking who owns something.',
  ),
  GameChoiceRound(
    id: 'tm-6',
    prompt: 'The chef who runs that cafe speaks three languages.',
    highlightedWord: 'who',
    options: ['Interrogative', 'Relative', 'Demonstrative', 'Reflexive'],
    correctIndex: 1,
    tip: 'Here "who" connects extra description back to "The chef".',
  ),
  GameChoiceRound(
    id: 'tm-7',
    prompt: 'Everyone cheered when the lights came back on.',
    highlightedWord: 'Everyone',
    options: ['Indefinite', 'Personal', 'Reciprocal', 'Possessive'],
    correctIndex: 0,
    tip: '"Everyone" refers to people generally rather than naming individuals.',
  ),
  GameChoiceRound(
    id: 'tm-8',
    prompt: 'The two friends always lend each other books.',
    highlightedWord: 'each other',
    options: ['Reflexive', 'Indefinite', 'Reciprocal', 'Demonstrative'],
    correctIndex: 2,
    tip: '"each other" shows a mutual action going both ways.',
  ),
  GameChoiceRound(
    id: 'tm-9',
    prompt: 'This is the quietest corner in the whole library.',
    highlightedWord: 'This',
    options: ['Possessive', 'Demonstrative', 'Personal', 'Indefinite'],
    correctIndex: 1,
    tip: '"This" points to one specific place right near the speaker.',
  ),
  GameChoiceRound(
    id: 'tm-10',
    prompt: 'Our team finished early, so now it is theirs to review.',
    highlightedWord: 'theirs',
    options: ['Personal', 'Reflexive', 'Relative', 'Possessive'],
    correctIndex: 3,
    tip: '"theirs" replaces "their turn" with no apostrophe.',
  ),
  GameChoiceRound(
    id: 'tm-11',
    prompt: 'Teammates cheered one another across the finish line.',
    highlightedWord: 'one another',
    options: ['Reciprocal', 'Reflexive', 'Indefinite', 'Personal'],
    correctIndex: 0,
    tip: '"one another" describes mutual support across a group.',
  ),
  GameChoiceRound(
    id: 'tm-12',
    prompt: 'Which would you rather watch tonight?',
    highlightedWord: 'Which',
    options: ['Relative', 'Interrogative', 'Demonstrative', 'Indefinite'],
    correctIndex: 1,
    tip: '"Which" asks a question about a specific choice.',
  ),
];

/// 12 fast-paced fill-in-the-blank rounds for Fix It Fast.
const List<GameChoiceRound> kFixItFastRounds = [
  GameChoiceRound(
    id: 'ff-1',
    prompt: 'Noah and ___ organized the picnic.',
    options: ['I', 'me', 'mine', 'myself'],
    correctIndex: 0,
    tip: 'It is the subject doing the action — use "I".',
  ),
  GameChoiceRound(
    id: 'ff-2',
    prompt: 'Please pass the salt to ___.',
    options: ['I', 'he', 'me', 'we'],
    correctIndex: 2,
    tip: 'After "to", use an object pronoun like "me".',
  ),
  GameChoiceRound(
    id: 'ff-3',
    prompt: 'That blue umbrella is ___.',
    options: ["her's", 'hers', 'she', 'her'],
    correctIndex: 1,
    tip: 'Possessive pronouns never take an apostrophe.',
  ),
  GameChoiceRound(
    id: 'ff-4',
    prompt: 'We painted the fence by ___.',
    options: ['ourself', 'ours', 'us', 'ourselves'],
    correctIndex: 3,
    tip: 'Match plural subject "We" with "ourselves".',
  ),
  GameChoiceRound(
    id: 'ff-5',
    prompt: 'Holding fresh mangoes: "___ smell amazing!"',
    options: ['This', 'That', 'These', 'Those'],
    correctIndex: 2,
    tip: 'Plural and close by takes "These".',
  ),
  GameChoiceRound(
    id: 'ff-6',
    prompt: '___ backpack is hanging by the door?',
    options: ["Who's", 'Whose', 'Whom', 'Who'],
    correctIndex: 1,
    tip: 'Ask about ownership with "Whose".',
  ),
  GameChoiceRound(
    id: 'ff-7',
    prompt: 'The singer ___ won last night is only nineteen.',
    options: ['which', 'who', 'what', 'whose'],
    correctIndex: 1,
    tip: 'Use "who" to link a description to a person.',
  ),
  GameChoiceRound(
    id: 'ff-8',
    prompt: 'Nobody ___ the answer to that riddle yet.',
    options: ['know', 'knowing', 'knows', 'are knowing'],
    correctIndex: 2,
    tip: '"Nobody" is singular, so pair with "knows".',
  ),
  GameChoiceRound(
    id: 'ff-9',
    prompt: 'The kittens chased ___ around the rug.',
    options: ['eachother', 'each other', 'each-others', 'it'],
    correctIndex: 1,
    tip: 'Always write "each other" as two separate words.',
  ),
  GameChoiceRound(
    id: 'ff-10',
    prompt: 'Look at that hawk far up in the sky. ___ is huge!',
    options: ['This', 'These', 'Those', 'That'],
    correctIndex: 3,
    tip: 'Singular and far away uses "That".',
  ),
  GameChoiceRound(
    id: 'ff-11',
    prompt: 'Everything in the gift basket ___ handmade.',
    options: ['is', 'are', 'were', 'be'],
    correctIndex: 0,
    tip: '"Everything" is always singular, so use "is".',
  ),
  GameChoiceRound(
    id: 'ff-12',
    prompt: 'Here is the book ___ changed my morning routine.',
    options: ['who', 'whom', 'that', 'whose'],
    correctIndex: 2,
    tip: 'Use "that" for essential details about a thing.',
  ),
];

/// 8 interactive Word Hunt sentence puzzles where learners tap every pronoun.
const List<WordHuntRound> kWordHuntRounds = [
  WordHuntRound(
    id: 'wh-1',
    tokens: ['She', 'handed', 'him', 'a', 'map', 'for', 'us.'],
    pronounIndices: {0, 2, 6},
    tip: '"She", "him", and "us" are all personal pronouns.',
  ),
  WordHuntRound(
    id: 'wh-2',
    tokens: ['This', 'is', 'mine,', 'and', 'that', 'is', 'yours.'],
    pronounIndices: {0, 2, 4, 6},
    tip: '"This/that" are demonstrative; "mine/yours" are possessive.',
  ),
  WordHuntRound(
    id: 'wh-3',
    tokens: ['Who', 'taught', 'himself', 'how', 'to', 'bake', 'it?'],
    pronounIndices: {0, 2, 6},
    tip: '"Who" (interrogative), "himself" (reflexive), and "it" (personal).',
  ),
  WordHuntRound(
    id: 'wh-4',
    tokens: ['Everyone', 'smiled', 'when', 'they', 'saw', 'theirs.'],
    pronounIndices: {0, 3, 5},
    tip: '"Everyone" (indefinite), "they" (personal), and "theirs" (possessive).',
  ),
  WordHuntRound(
    id: 'wh-5',
    tokens: ['The', 'friend', 'who', 'called', 'me', 'brought', 'these.'],
    pronounIndices: {2, 4, 6},
    tip: '"who" (relative), "me" (personal), and "these" (demonstrative).',
  ),
  WordHuntRound(
    id: 'wh-6',
    tokens: ['We', 'reminded', 'ourselves', 'to', 'thank', 'them.'],
    pronounIndices: {0, 2, 5},
    tip: '"We" and "them" are personal; "ourselves" is reflexive.',
  ),
  WordHuntRound(
    id: 'wh-7',
    tokens: ['Somebody', 'left', 'something', 'here', 'for', 'you.'],
    pronounIndices: {0, 2, 5},
    tip: '"Somebody" and "something" are indefinite; "you" is personal.',
  ),
  WordHuntRound(
    id: 'wh-8',
    tokens: ['Which', 'of', 'those', 'will', 'she', 'choose?'],
    pronounIndices: {0, 2, 4},
    tip: '"Which" (interrogative), "those" (demonstrative), and "she" (personal).',
  ),
];

/// Returns a shuffled list of choice rounds for Type Matcher or Fix It Fast.
List<GameChoiceRound> buildChoiceRounds(
  GameModeKind mode, {
  int count = 6,
  int? seed,
}) {
  final source =
      mode == GameModeKind.typeMatcher ? kTypeMatcherRounds : kFixItFastRounds;
  final copy = [...source];
  copy.shuffle(seed != null ? Random(seed) : Random());
  return copy.take(count).toList();
}

/// Returns a shuffled list of Word Hunt puzzles.
List<WordHuntRound> buildWordHuntRounds({
  int count = 5,
  int? seed,
}) {
  final copy = [...kWordHuntRounds];
  copy.shuffle(seed != null ? Random(seed) : Random());
  return copy.take(count).toList();
}
