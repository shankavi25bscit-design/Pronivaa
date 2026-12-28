import '../models/learning_module_lesson.dart';

/// Core introduction shown at the top of the Pronoun Learning Module.
const String kPronounModuleOverviewTitle = 'What Is a Pronoun?';
const String kPronounModuleOverviewDefinition =
    'A pronoun is a short word that takes the place of a noun (a person, place, or thing) so you do not have to repeat the same name over and over.';
const String kPronounModuleOverviewExplanation =
    'Instead of saying "Maya lost Maya\'s keys, so Maya looked for Maya\'s keys," you can say "Maya lost her keys, so she looked for them." Pronouns make speech and writing sound natural and clear.';

/// Structured learning units with definitions, simple explanations, and
/// real-life examples across everyday situations.
const List<LearningModuleUnit> kLearningModuleUnits = [
  LearningModuleUnit(
    id: 'mod-personal',
    topicId: 'personal',
    title: 'Personal Pronouns',
    definition:
        'Words that refer to specific people or things, changing form depending on whether they do the action (subject) or receive it (object).',
    simpleExplanation:
        'Use subject pronouns (I, he, she, we, they) before the verb, and object pronouns (me, him, her, us, them) after a verb or preposition.',
    keyPronouns: ['I', 'me', 'you', 'he', 'him', 'she', 'her', 'we', 'us', 'they', 'them'],
    examples: [
      RealLifeExample(
        contextLabel: 'At the Office',
        sentence: 'Priya and I finished the report, and the manager thanked us.',
        highlightedPronoun: 'I / us',
        explanation: '"I" is part of the subject doing the work; "us" receives the thanks.',
      ),
      RealLifeExample(
        contextLabel: 'Texting a Friend',
        sentence: 'Can you call me when they arrive at the station?',
        highlightedPronoun: 'you / me / they',
        explanation: '"you" and "they" perform actions, while "me" receives the call.',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-possessive',
    topicId: 'possessive',
    title: 'Possessive Pronouns',
    definition:
        'Words that show ownership and stand alone without needing a noun right after them.',
    simpleExplanation:
        'They answer "Whose is it?" in one word—never add an apostrophe to possessive pronouns like yours, hers, ours, or theirs.',
    keyPronouns: ['mine', 'yours', 'his', 'hers', 'ours', 'theirs'],
    examples: [
      RealLifeExample(
        contextLabel: 'At a Café',
        sentence: 'Is this umbrella yours, or is it mine?',
        highlightedPronoun: 'yours / mine',
        explanation: 'Both replace "your umbrella" and "my umbrella" cleanly.',
      ),
      RealLifeExample(
        contextLabel: 'Sharing Seats',
        sentence: 'Our table is by the window, and theirs is near the patio.',
        highlightedPronoun: 'theirs',
        explanation: '"theirs" stands alone to mean "their table."',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-reflexive',
    topicId: 'reflexive',
    title: 'Reflexive Pronouns',
    definition:
        'Pronouns ending in -self or -selves used when the subject and the object of a sentence are the same person or group.',
    simpleExplanation:
        'Use them when someone does an action to or for themselves—not as a replacement for "me" or "I" with another person.',
    keyPronouns: ['myself', 'yourself', 'himself', 'herself', 'itself', 'ourselves', 'themselves'],
    examples: [
      RealLifeExample(
        contextLabel: 'Learning a Skill',
        sentence: 'She taught herself how to bake sourdough bread.',
        highlightedPronoun: 'herself',
        explanation: '"She" and "herself" refer to the exact same person.',
      ),
      RealLifeExample(
        contextLabel: 'Hosting Guests',
        sentence: 'Please help yourselves to coffee and snacks.',
        highlightedPronoun: 'yourselves',
        explanation: 'Addresses a group of guests doing the action for themselves.',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-demonstrative',
    topicId: 'demonstrative',
    title: 'Demonstrative Pronouns',
    definition:
        'Pronouns that point to specific things and show whether they are near or far in distance or time.',
    simpleExplanation:
        'Use "this" (singular) and "these" (plural) for things close by; use "that" (singular) and "those" (plural) for things farther away.',
    keyPronouns: ['this', 'that', 'these', 'those'],
    examples: [
      RealLifeExample(
        contextLabel: 'Grocery Shopping',
        sentence: 'These are fresher than those on the top shelf.',
        highlightedPronoun: 'These / those',
        explanation: '"These" points to items in your hands; "those" points farther away.',
      ),
      RealLifeExample(
        contextLabel: 'Showing a Photo',
        sentence: 'This is the park where we met last summer.',
        highlightedPronoun: 'This',
        explanation: 'Points directly to the single photo you are holding.',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-relative',
    topicId: 'relative',
    title: 'Relative Pronouns',
    definition:
        'Linking pronouns that introduce a descriptive clause and connect it to a noun mentioned earlier.',
    simpleExplanation:
        'Use "who" for people, "which" for things, "that" for people or things, and "whose" to show belonging.',
    keyPronouns: ['who', 'whom', 'whose', 'which', 'that'],
    examples: [
      RealLifeExample(
        contextLabel: 'Making an Introduction',
        sentence: 'The neighbor who helped us move brought fresh mangoes.',
        highlightedPronoun: 'who',
        explanation: 'Connects "The neighbor" to the action "helped us move."',
      ),
      RealLifeExample(
        contextLabel: 'Recommending a Book',
        sentence: 'The novel that you lent me was hard to put down.',
        highlightedPronoun: 'that',
        explanation: 'Links "The novel" to the detail "you lent me."',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-interrogative',
    topicId: 'interrogative',
    title: 'Interrogative Pronouns',
    definition:
        'Question words that stand in for the unknown person or thing you are asking about.',
    simpleExplanation:
        'Start questions with "who" for people, "what" for general things, "which" for a limited choice, and "whose" for ownership.',
    keyPronouns: ['who', 'whom', 'whose', 'which', 'what'],
    examples: [
      RealLifeExample(
        contextLabel: 'Ordering Lunch',
        sentence: 'Which would you prefer: the soup or the wrap?',
        highlightedPronoun: 'Which',
        explanation: 'Used because there is a clear, limited set of options.',
      ),
      RealLifeExample(
        contextLabel: 'Lost & Found',
        sentence: 'Whose backpack is sitting by the front desk?',
        highlightedPronoun: 'Whose',
        explanation: 'Asks who owns the backpack without repeating a name.',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-indefinite',
    topicId: 'indefinite',
    title: 'Indefinite Pronouns',
    definition:
        'Pronouns that refer to people, places, or things in a general way without naming an exact one.',
    simpleExplanation:
        'Words ending in -one, -body, or -thing (like everyone, somebody, nothing) are always singular and take singular verbs.',
    keyPronouns: ['everyone', 'someone', 'anyone', 'nobody', 'everything', 'each', 'many', 'several'],
    examples: [
      RealLifeExample(
        contextLabel: 'Team Meeting',
        sentence: 'Everyone is ready to begin the presentation.',
        highlightedPronoun: 'Everyone',
        explanation: 'Takes the singular verb "is" even though it refers to the whole group.',
      ),
      RealLifeExample(
        contextLabel: 'Helping Out',
        sentence: 'Did anybody leave a charger in the conference room?',
        highlightedPronoun: 'anybody',
        explanation: 'Refers to an unspecified person in a natural question.',
      ),
    ],
  ),
  LearningModuleUnit(
    id: 'mod-reciprocal',
    topicId: 'reciprocal',
    title: 'Reciprocal Pronouns',
    definition:
        'Pronouns used when two or more people perform the same action toward one another.',
    simpleExplanation:
        'Use "each other" for two people and "one another" for three or more people—never use them for a single person.',
    keyPronouns: ['each other', 'one another'],
    examples: [
      RealLifeExample(
        contextLabel: 'Between Two Friends',
        sentence: 'Sam and Leo send each other voice notes every morning.',
        highlightedPronoun: 'each other',
        explanation: 'Both Sam and Leo do the same action for the other.',
      ),
      RealLifeExample(
        contextLabel: 'In a Study Group',
        sentence: 'The teammates encouraged one another before the finals.',
        highlightedPronoun: 'one another',
        explanation: 'Describes mutual support among a group of three or more.',
      ),
    ],
  ),
];
