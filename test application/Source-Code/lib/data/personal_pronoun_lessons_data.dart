/// A paired Subject vs Object pronoun row for quick comparison.
class SubjectObjectPair {
  const SubjectObjectPair({
    required this.personLabel,
    required this.subject,
    required this.object,
    required this.example,
  });

  final String personLabel;
  final String subject;
  final String object;
  final String example;
}

/// An everyday example focused on subject or object pronoun usage.
class PersonalPronounExample {
  const PersonalPronounExample({
    required this.kind,
    required this.situation,
    required this.sentence,
    required this.highlightedPronoun,
    required this.tip,
  });

  final String kind; // 'Subject' or 'Object'
  final String situation;
  final String sentence;
  final String highlightedPronoun;
  final String tip;
}

/// A practice question specifically testing subject vs object pronouns.
class PersonalPronounQuestion {
  const PersonalPronounQuestion({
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

const List<SubjectObjectPair> kSubjectObjectPairs = [
  SubjectObjectPair(
    personLabel: '1st Singular',
    subject: 'I',
    object: 'me',
    example: 'I called Maya, and Maya called me back.',
  ),
  SubjectObjectPair(
    personLabel: '2nd Person',
    subject: 'you',
    object: 'you',
    example: 'You helped the team, and the team thanked you.',
  ),
  SubjectObjectPair(
    personLabel: '3rd Singular (M)',
    subject: 'he',
    object: 'him',
    example: 'He cooked dinner, and we invited him to sit.',
  ),
  SubjectObjectPair(
    personLabel: '3rd Singular (F)',
    subject: 'she',
    object: 'her',
    example: 'She sent the file, and I replied to her.',
  ),
  SubjectObjectPair(
    personLabel: '3rd Singular (Thing)',
    subject: 'it',
    object: 'it',
    example: 'It rained all morning, so we waited for it to stop.',
  ),
  SubjectObjectPair(
    personLabel: '1st Plural',
    subject: 'we',
    object: 'us',
    example: 'We arrived early, and the host greeted us.',
  ),
  SubjectObjectPair(
    personLabel: '3rd Plural',
    subject: 'they',
    object: 'them',
    example: 'They brought snacks, and everyone thanked them.',
  ),
];

const List<PersonalPronounExample> kPersonalPronounExamples = [
  PersonalPronounExample(
    kind: 'Subject',
    situation: 'Morning Commute',
    sentence: 'She takes the 8:15 train every weekday.',
    highlightedPronoun: 'She',
    tip: '"She" performs the action "takes", so use the subject form.',
  ),
  PersonalPronounExample(
    kind: 'Subject',
    situation: 'Group Project',
    sentence: 'Liam and I presented the slides to the class.',
    highlightedPronoun: 'I',
    tip: '"Liam and I" is the subject doing the action "presented".',
  ),
  PersonalPronounExample(
    kind: 'Object',
    situation: 'At a Café',
    sentence: 'The barista handed me the iced latte.',
    highlightedPronoun: 'me',
    tip: '"me" receives the action after the verb "handed".',
  ),
  PersonalPronounExample(
    kind: 'Object',
    situation: 'Team Update',
    sentence: 'Please send the notes to him before noon.',
    highlightedPronoun: 'him',
    tip: 'After a preposition ("to"), always use the object form ("him").',
  ),
];

const List<PersonalPronounQuestion> kPersonalPronounQuestions = [
  PersonalPronounQuestion(
    id: 'ppl-1',
    prompt: 'Choose the correct subject pronoun: "___ and Noah are organizing the event."',
    options: ['Me', 'I', 'Us', 'Him'],
    correctIndex: 1,
    explanation: '"I" is part of the subject doing the action "are organizing".',
  ),
  PersonalPronounQuestion(
    id: 'ppl-2',
    prompt: 'Choose the correct object pronoun: "Could you pass the salt to ___?"',
    options: ['she', 'we', 'her', 'they'],
    correctIndex: 2,
    explanation: 'After the preposition "to", use the object pronoun "her".',
  ),
  PersonalPronounQuestion(
    id: 'ppl-3',
    prompt: 'Choose the correct pronoun: "The teacher praised ___ for finishing early."',
    options: ['they', 'we', 'us', 'I'],
    correctIndex: 2,
    explanation: '"us" receives the action after the verb "praised".',
  ),
  PersonalPronounQuestion(
    id: 'ppl-4',
    prompt: 'Choose the correct pronoun: "___ waited outside until the doors opened."',
    options: ['Them', 'They', 'Us', 'Me'],
    correctIndex: 1,
    explanation: '"They" is the subject performing the action "waited".',
  ),
  PersonalPronounQuestion(
    id: 'ppl-5',
    prompt: 'Choose the correct pronoun: "Just between you and ___, the surprise is ready."',
    options: ['I', 'me', 'we', 'he'],
    correctIndex: 1,
    explanation: 'After the preposition "between", always use the object pronoun "me".',
  ),
];
