/// A fill-in-the-blank sentence exercise for practicing pronoun usage.
class FillInBlankItem {
  const FillInBlankItem({
    required this.id,
    required this.categoryLabel,
    required this.beforeBlank,
    required this.afterBlank,
    required this.correctPronoun,
    required this.wordBank,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final String categoryLabel;
  final String beforeBlank;
  final String afterBlank;
  final String correctPronoun;
  final List<String> wordBank;
  final String hint;
  final String explanation;
}

const List<FillInBlankItem> kFillInBlankItems = [
  FillInBlankItem(
    id: 'fib-1',
    categoryLabel: 'Personal (Subject)',
    beforeBlank: 'Maya and ',
    afterBlank: ' are meeting at the library after lunch.',
    correctPronoun: 'I',
    wordBank: ['I', 'me', 'myself', 'us'],
    hint: 'The blank is part of the subject doing the action "are meeting".',
    explanation: 'Use the subject pronoun "I" before the verb.',
  ),
  FillInBlankItem(
    id: 'fib-2',
    categoryLabel: 'Personal (Object)',
    beforeBlank: 'Please send the updated schedule to ',
    afterBlank: ' before 5 PM.',
    correctPronoun: 'me',
    wordBank: ['I', 'me', 'my', 'mine'],
    hint: 'The blank comes right after the preposition "to".',
    explanation: 'After a preposition like "to", use the object pronoun "me".',
  ),
  FillInBlankItem(
    id: 'fib-3',
    categoryLabel: 'Possessive',
    beforeBlank: 'I left my notebook at home, so I borrowed ',
    afterBlank: '.',
    correctPronoun: 'hers',
    wordBank: ['her', 'hers', "her's", 'she'],
    hint: 'We need a possessive pronoun that stands alone without a noun.',
    explanation: '"hers" stands alone to mean "her notebook" and has no apostrophe.',
  ),
  FillInBlankItem(
    id: 'fib-4',
    categoryLabel: 'Reflexive',
    beforeBlank: 'He taught ',
    afterBlank: ' how to play the guitar using online videos.',
    correctPronoun: 'himself',
    wordBank: ['him', 'his', 'himself', 'he'],
    hint: 'The subject "He" does the action to the same person.',
    explanation: 'Use the reflexive pronoun "himself" when subject and object match.',
  ),
  FillInBlankItem(
    id: 'fib-5',
    categoryLabel: 'Demonstrative',
    beforeBlank: '',
    afterBlank: ' are the fresh strawberries we picked this morning.',
    correctPronoun: 'These',
    wordBank: ['This', 'That', 'These', 'Them'],
    hint: 'The verb "are" is plural and the berries are right here.',
    explanation: 'Use "These" for plural items that are close by.',
  ),
  FillInBlankItem(
    id: 'fib-6',
    categoryLabel: 'Relative',
    beforeBlank: 'The colleague ',
    afterBlank: ' helped me debug the issue is on vacation today.',
    correctPronoun: 'who',
    wordBank: ['which', 'who', 'whom', 'whose'],
    hint: 'We are referring to a person ("The colleague") doing the action.',
    explanation: 'Use "who" to link a descriptive clause to a person.',
  ),
  FillInBlankItem(
    id: 'fib-7',
    categoryLabel: 'Indefinite',
    beforeBlank: '',
    afterBlank: ' is welcome to join our weekend study group.',
    correctPronoun: 'Everyone',
    wordBank: ['Everyone', 'All', 'Many', 'They'],
    hint: 'Notice the singular verb "is" right after the blank.',
    explanation: '"Everyone" is singular and pairs naturally with "is".',
  ),
  FillInBlankItem(
    id: 'fib-8',
    categoryLabel: 'Reciprocal',
    beforeBlank: 'The two sisters always support ',
    afterBlank: ' during exams.',
    correctPronoun: 'each other',
    wordBank: ['themselves', 'each other', 'one another', 'them'],
    hint: 'Two people are giving mutual support.',
    explanation: 'Use "each other" for mutual action between two people.',
  ),
];
