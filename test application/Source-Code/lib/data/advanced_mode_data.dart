/// A complex-sentence grammar pattern for Advanced Learning Mode.
class AdvancedGrammarLesson {
  const AdvancedGrammarLesson({
    required this.id,
    required this.title,
    required this.ruleSummary,
    required this.complexSentence,
    required this.highlightedPronoun,
    required this.breakdownNote,
  });

  final String id;
  final String title;
  final String ruleSummary;
  final String complexSentence;
  final String highlightedPronoun;
  final String breakdownNote;
}

/// A challenging multi-clause pronoun exercise.
class AdvancedExercise {
  const AdvancedExercise({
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

/// A grammar activity item comparing closely matched complex sentences.
class AdvancedGrammarActivityItem {
  const AdvancedGrammarActivityItem({
    required this.id,
    required this.focus,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String focus;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

const List<AdvancedGrammarLesson> kAdvancedLessons = [
  AdvancedGrammarLesson(
    id: 'adv-1',
    title: 'Who vs. Whom in Embedded Clauses',
    ruleSummary:
        'Use "who" when the pronoun is the subject of the embedded clause (even if a phrase like "I think" follows), and "whom" when it is the object.',
    complexSentence:
        'The architect who we heard won the prize designed the library.',
    highlightedPronoun: 'who',
    breakdownNote:
        'Ignore "we heard" mentally: "who won the prize" needs subject "who".',
  ),
  AdvancedGrammarLesson(
    id: 'adv-2',
    title: 'Indefinite Pronouns & Agreement',
    ruleSummary:
        'Singular indefinite pronouns (each, neither, everyone) take singular verbs and pronouns—even when followed by a plural "of" phrase.',
    complexSentence:
        'Each of the engineers submitted her final prototype before Friday.',
    highlightedPronoun: 'Each / her',
    breakdownNote:
        '"Each" is the true subject (singular), not "engineers".',
  ),
  AdvancedGrammarLesson(
    id: 'adv-3',
    title: 'Compound Objects After Prepositions',
    ruleSummary:
        'Every pronoun inside a compound prepositional object must stay in the object case (me, him, her, us, them).',
    complexSentence:
        'Between the lead researcher and me, the timeline still needs revision.',
    highlightedPronoun: 'me',
    breakdownNote:
        'Both "the lead researcher" and "me" are objects of "Between".',
  ),
  AdvancedGrammarLesson(
    id: 'adv-4',
    title: 'Possessive Relative Clauses (Whose)',
    ruleSummary:
        'Use "whose" to connect a noun to something it owns or relates to—never confuse it with "who\'s" (who is).',
    complexSentence:
        'The startup whose prototype impressed the panel secured seed funding.',
    highlightedPronoun: 'whose',
    breakdownNote:
        '"whose prototype" shows that the prototype belongs to the startup.',
  ),
];

const List<AdvancedExercise> kAdvancedExercises = [
  AdvancedExercise(
    id: 'adv-ex-1',
    prompt:
        'Complete the complex sentence: "The candidate ___ the committee interviewed yesterday has accepted the offer."',
    options: ['who', 'whom', 'whose', 'which'],
    correctIndex: 1,
    explanation:
        'The committee interviewed "him/her", so the object form "whom" is required.',
  ),
  AdvancedExercise(
    id: 'adv-ex-2',
    prompt:
        'Complete the sentence: "Neither of the presenters brought ___ notes to the podium."',
    options: ['their', 'his or her', 'them', 'theirs'],
    correctIndex: 1,
    explanation:
        '"Neither" is grammatically singular, matching "his or her" in formal usage.',
  ),
  AdvancedExercise(
    id: 'adv-ex-3',
    prompt:
        'Complete the sentence: "The award was divided equally among Priya, Daniel, and ___."',
    options: ['I', 'myself', 'me', 'mine'],
    correctIndex: 2,
    explanation:
        'After the preposition "among", use the object pronoun "me".',
  ),
];

const List<AdvancedGrammarActivityItem> kAdvancedGrammarActivities = [
  AdvancedGrammarActivityItem(
    id: 'aga-1',
    focus: 'Embedded Clause Case',
    options: [
      'Give the scholarship to whoever needs it most.',
      'Give the scholarship to whomever needs it most.',
    ],
    correctIndex: 0,
    explanation:
        '"whoever" is the subject of the clause "whoever needs it most".',
  ),
  AdvancedGrammarActivityItem(
    id: 'aga-2',
    focus: 'Than / As Comparisons',
    options: [
      'She is more experienced in data modeling than me.',
      'She is more experienced in data modeling than I am.',
    ],
    correctIndex: 1,
    explanation:
        'Completing the comparison ("than I am") makes the subject pronoun clear and formal.',
  ),
];
