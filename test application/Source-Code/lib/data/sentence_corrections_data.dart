import 'dart:math';

import '../models/sentence_correction.dart';

/// Twelve realistic everyday sentences with one clear pronoun mistake each,
/// spanning all 8 pronoun types taught in Proniva.
const List<SentenceCorrectionItem> kSentenceCorrectionItems = [
  SentenceCorrectionItem(
    id: 'sc-1',
    topicId: 'personal',
    pronounType: 'Personal',
    context: 'With Friends',
    tokens: ['Me', 'and', 'Sara', 'walked', 'to', 'the', 'library.'],
    mistakeIndex: 0,
    options: ['Us', 'I', 'Mine'],
    correctOptionIndex: 1,
    hint: 'Check the pronoun doing the action "walked".',
    explanation:
        'Since the speaker is part of the subject doing the action, use "I" (and politely say "Sara and I walked to the library").',
  ),
  SentenceCorrectionItem(
    id: 'sc-2',
    topicId: 'personal',
    pronounType: 'Personal',
    context: 'At Work',
    tokens: ['Please', 'send', 'the', 'notes', 'to', 'Tom', 'and', 'I.'],
    mistakeIndex: 7,
    options: ['we', 'my', 'me'],
    correctOptionIndex: 2,
    hint: 'Look at the pronoun coming after the preposition "to".',
    explanation:
        'After a preposition like "to", use the object pronoun "me" instead of the subject pronoun "I".',
  ),
  SentenceCorrectionItem(
    id: 'sc-3',
    topicId: 'possessive',
    pronounType: 'Possessive',
    context: 'Lost & Found',
    tokens: ['That', 'blue', 'umbrella', 'is', "your's."],
    mistakeIndex: 4,
    options: ['yours', 'you', 'your'],
    correctOptionIndex: 0,
    hint: 'Check whether possessive pronouns ever take an apostrophe.',
    explanation:
        'Possessive pronouns ("yours", "hers", "ours", "theirs") never use an apostrophe.',
  ),
  SentenceCorrectionItem(
    id: 'sc-4',
    topicId: 'possessive',
    pronounType: 'Possessive',
    context: 'Travel',
    tokens: ['Our', 'seats', 'are', 'downstairs,', 'and', 'their', 'are', 'upstairs.'],
    mistakeIndex: 5,
    options: ['them', 'theirs', 'they'],
    correctOptionIndex: 1,
    hint: 'Look for a word showing ownership that stands alone without a noun.',
    explanation:
        '"their" must be followed by a noun ("their seats"). To stand alone, use the possessive pronoun "theirs".',
  ),
  SentenceCorrectionItem(
    id: 'sc-5',
    topicId: 'reflexive',
    pronounType: 'Reflexive',
    context: 'DIY Project',
    tokens: ['He', 'built', 'the', 'wooden', 'shelf', 'all', 'by', 'hisself.'],
    mistakeIndex: 7,
    options: ['him', 'his', 'himself'],
    correctOptionIndex: 2,
    hint: 'Check the ending of the "-self" word.',
    explanation:
        '"hisself" is non-standard English. The correct singular reflexive pronoun is "himself".',
  ),
  SentenceCorrectionItem(
    id: 'sc-6',
    topicId: 'reflexive',
    pronounType: 'Reflexive',
    context: 'Team Email',
    tokens: ['Email', 'Priya', 'or', 'myself', 'with', 'any', 'questions.'],
    mistakeIndex: 3,
    options: ['me', 'I', 'mine'],
    correctOptionIndex: 0,
    hint: 'Only use "-self" when the subject of the sentence is the same person.',
    explanation:
        'Because you are simply receiving the email (not also the subject "I"), use the clear object pronoun "me".',
  ),
  SentenceCorrectionItem(
    id: 'sc-7',
    topicId: 'demonstrative',
    pronounType: 'Demonstrative',
    context: 'At a Bakery',
    tokens: ['This', 'are', 'the', 'warmest', 'muffins', 'on', 'the', 'tray.'],
    mistakeIndex: 0,
    options: ['These', 'That', 'It'],
    correctOptionIndex: 0,
    hint: 'Match the pointing word to the plural noun "muffins".',
    explanation:
        '"muffins" and "are" are plural, so use the plural near-pointing pronoun "These" instead of singular "This".',
  ),
  SentenceCorrectionItem(
    id: 'sc-8',
    topicId: 'interrogative',
    pronounType: 'Interrogative',
    context: 'Hallway',
    tokens: ["Who's", 'keys', 'are', 'sitting', 'on', 'the', 'table?'],
    mistakeIndex: 0,
    options: ['Who', 'Whose', 'Whom'],
    correctOptionIndex: 1,
    hint: 'Try reading "Who is keys..." aloud to spot the mix-up.',
    explanation:
        '"Who\'s" means "who is". To ask who owns the keys, use "Whose".',
  ),
  SentenceCorrectionItem(
    id: 'sc-9',
    topicId: 'relative',
    pronounType: 'Relative',
    context: 'Storytelling',
    tokens: ['The', 'doctor', 'which', 'helped', 'my', 'dad', 'retired', 'today.'],
    mistakeIndex: 2,
    options: ['what', 'it', 'who'],
    correctOptionIndex: 2,
    hint: 'Check the linking word referring to a person ("The doctor").',
    explanation:
        'Use "who" when connecting extra description to a person; use "which" or "that" for things.',
  ),
  SentenceCorrectionItem(
    id: 'sc-10',
    topicId: 'indefinite',
    pronounType: 'Indefinite',
    context: 'Study Group',
    tokens: ['Does', 'many', 'know', 'the', 'new', 'meeting', 'time?'],
    mistakeIndex: 1,
    options: ['anyone', 'both', 'several'],
    correctOptionIndex: 0,
    hint: 'Look at the singular verb "Does" and match it with a singular general word.',
    explanation:
        '"many" is plural, so it clashes with "Does". Use the singular indefinite pronoun "anyone".',
  ),
  SentenceCorrectionItem(
    id: 'sc-11',
    topicId: 'indefinite',
    pronounType: 'Indefinite',
    context: 'At Home',
    tokens: ['Can', 'nobody', 'help', 'me', 'carry', 'these', 'bags?'],
    mistakeIndex: 1,
    options: ['nothing', 'somebody', 'several'],
    correctOptionIndex: 1,
    hint: 'Think about which word makes a polite request for help.',
    explanation:
        '"somebody" (or "anybody") makes a natural request; "nobody" accidentally asks if zero people can help.',
  ),
  SentenceCorrectionItem(
    id: 'sc-12',
    topicId: 'reciprocal',
    pronounType: 'Reciprocal',
    context: 'Sports Team',
    tokens: ['The', 'teammates', 'cheered', 'eachother', 'after', 'the', 'match.'],
    mistakeIndex: 3,
    options: ['hisself', 'each-others', 'each other'],
    correctOptionIndex: 2,
    hint: 'Look closely at how the mutual pronoun is spelled.',
    explanation:
        'Reciprocal pronoun "each other" is always written as two separate words with no hyphen or "s".',
  ),
];

/// Returns a shuffled list of sentence correction puzzles.
List<SentenceCorrectionItem> buildSentenceCorrectionSet({
  int count = 6,
  int? seed,
}) {
  final copy = [...kSentenceCorrectionItems];
  copy.shuffle(seed != null ? Random(seed) : Random());
  return copy.take(count).toList();
}
