import 'dart:math';

import '../models/pronoun_topic.dart';

/// Offline-first curriculum covering 8 everyday types of pronouns.
const List<PronounTopic> kPronounTopics = [
  PronounTopic(
    id: 'personal',
    title: 'Personal Pronouns',
    subtitle: 'Replace names of people and things',
    category: PronounCategory.core,
    explanation:
        'Personal pronouns stand in for specific people, animals, or things so you do not have to repeat the same name in every sentence. Subject pronouns (I, you, he, she, it, we, they) do the action, while object pronouns (me, you, him, her, it, us, them) receive the action.',
    commonPronouns: [
      'I',
      'you',
      'he',
      'she',
      'it',
      'we',
      'they',
      'me',
      'him',
      'her',
      'us',
      'them',
    ],
    keyRules: [
      'Use subject pronouns (I, he, she, we, they) before the main verb.',
      'Use object pronouns (me, him, her, us, them) after a verb or preposition like "to", "for", or "with".',
      'When talking about another person and yourself, put the other person first: "Maya and I" or "Maya and me".',
      'Check the pronoun alone by removing the other person: "Give it to me" (not "Give it to I").',
    ],
    commonMistake:
        'Saying "Me and Sara went home" instead of "Sara and I went home". Since it is the subject doing the action, use "I".',
    guidedPrompt:
        'Write a sentence about something you and a friend did today using one subject pronoun and one object pronoun.',
    examples: [
      UsageExample(
        situation: 'At Work',
        sentence: 'Rohan finished the report, and he emailed it to us.',
        highlightedPronoun: 'he',
        tip: '"he" is the subject doing the action; "it" and "us" are object pronouns receiving it.',
      ),
      UsageExample(
        situation: 'With Friends',
        sentence: 'Priya invited me to join them for lunch.',
        highlightedPronoun: 'me',
        tip: '"me" comes after the verb "invited", so we use the object form.',
      ),
      UsageExample(
        situation: 'Daily Chat',
        sentence: 'They waited at the bus stop because it was raining.',
        highlightedPronoun: 'They',
        tip: '"They" replaces plural names, and "it" refers to the weather.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'per-1',
        topicId: 'personal',
        prompt: 'Choose the best pronoun: "Daniel and ___ walked to the library."',
        options: ['me', 'I', 'us', 'them'],
        correctIndex: 1,
        explanation:
            '"Daniel and I" is the subject performing the action "walked", so use the subject pronoun "I".',
      ),
      PracticeQuestion(
        id: 'per-2',
        topicId: 'personal',
        prompt: 'Choose the best pronoun: "The coach sent ___ a schedule update."',
        options: ['we', 'they', 'us', 'I'],
        correctIndex: 2,
        explanation:
            '"us" comes after the verb "sent", so it needs an object pronoun.',
      ),
      PracticeQuestion(
        id: 'per-3',
        topicId: 'personal',
        prompt: 'Which pronoun replaces "the laptop" in "I left ___ on the desk"?',
        options: ['it', 'them', 'he', 'they'],
        correctIndex: 0,
        explanation:
            '"the laptop" is a singular object, so replace it with "it".',
      ),
      PracticeQuestion(
        id: 'per-4',
        topicId: 'personal',
        prompt: 'Choose the best pronoun: "Between you and ___, this plan is great."',
        options: ['I', 'me', 'my', 'mine'],
        correctIndex: 1,
        explanation:
            'After the preposition "between", always use the object pronoun "me".',
      ),
    ],
  ),
  PronounTopic(
    id: 'possessive',
    title: 'Possessive Pronouns',
    subtitle: 'Show who owns something without repeating the noun',
    category: PronounCategory.core,
    explanation:
        'Possessive pronouns show ownership and stand completely on their own. Words like "mine", "yours", "his", "hers", "ours", and "theirs" replace both the owner and the thing being owned, making your sentences shorter and smoother.',
    commonPronouns: [
      'mine',
      'yours',
      'his',
      'hers',
      'ours',
      'theirs',
    ],
    keyRules: [
      'Possessive pronouns stand alone — do not put a noun right after them ("That bag is mine", not "mine bag").',
      'Never add an apostrophe to possessive pronouns: write "yours", "hers", "ours", and "theirs" without "\'s".',
      'Words before a noun (my, your, his, her, its, our, their) are possessive determiners; possessive pronouns replace the noun.',
    ],
    commonMistake:
        'Writing "That umbrella is your\'s" or "The blue bike is her\'s". Possessive pronouns never take an apostrophe.',
    guidedPrompt:
        'Write a sentence comparing something that belongs to you with something that belongs to someone else (for example, using "mine" or "theirs").',
    examples: [
      UsageExample(
        situation: 'In Class',
        sentence: 'This notebook is mine, and the green one is hers.',
        highlightedPronoun: 'mine',
        tip: 'Both "mine" and "hers" replace "my notebook" and "her notebook".',
      ),
      UsageExample(
        situation: 'At Home',
        sentence: 'We finished our chores; have they started theirs?',
        highlightedPronoun: 'theirs',
        tip: '"theirs" stands in for "their chores" without repeating the word.',
      ),
      UsageExample(
        situation: 'Travel',
        sentence: 'Our seats are by the window, and yours are across the aisle.',
        highlightedPronoun: 'yours',
        tip: 'No apostrophe is needed in "yours".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'pos-1',
        topicId: 'possessive',
        prompt: 'Choose the right word: "You forgot your charger, so you can borrow ___."',
        options: ['my', 'mine', 'me', "mine's"],
        correctIndex: 1,
        explanation:
            '"mine" stands alone to replace "my charger". "my" must be followed by a noun.',
      ),
      PracticeQuestion(
        id: 'pos-2',
        topicId: 'possessive',
        prompt: 'Which sentence is punctuated correctly?',
        options: [
          "The winning poster is her's.",
          "The winning poster is their's.",
          'The winning poster is theirs.',
          "The winning poster is our's.",
        ],
        correctIndex: 2,
        explanation:
            'Possessive pronouns (hers, theirs, ours, yours) never use an apostrophe.',
      ),
      PracticeQuestion(
        id: 'pos-3',
        topicId: 'possessive',
        prompt: 'Replace the repeated phrase: "Our garden is small, but ___ is huge."',
        options: ['their', 'them', 'theirs', 'they'],
        correctIndex: 2,
        explanation:
            '"theirs" replaces "their garden" cleanly and avoids repetition.',
      ),
      PracticeQuestion(
        id: 'pos-4',
        topicId: 'possessive',
        prompt: 'Choose the best pronoun: "Maya found her keys, and Sam finally found ___."',
        options: ['him', 'his', 'he', "his's"],
        correctIndex: 1,
        explanation:
            '"his" acts as both a determiner and a standalone possessive pronoun here ("his keys"), with no apostrophe.',
      ),
    ],
  ),
  PronounTopic(
    id: 'reflexive',
    title: 'Reflexive Pronouns',
    subtitle: 'Point back to the subject doing the action',
    category: PronounCategory.core,
    explanation:
        'Reflexive pronouns end in "-self" (singular) or "-selves" (plural). We use them when the person doing the action and the person receiving the action are the same. They can also add emphasis (often called intensive use), like "I fixed it myself."',
    commonPronouns: [
      'myself',
      'yourself',
      'himself',
      'herself',
      'itself',
      'ourselves',
      'yourselves',
      'themselves',
    ],
    keyRules: [
      'Match the reflexive pronoun to the subject: I -> myself, she -> herself, they -> themselves.',
      'Use "-self" for one person and "-selves" for two or more people (yourself vs yourselves).',
      'Do not use "myself" simply to sound polite in place of "I" or "me" ("Please send it to me", not "to myself").',
    ],
    commonMistake:
        'Saying "Contact Ananya or myself for details." Use "me" unless the subject of the sentence is also "I".',
    guidedPrompt:
        'Write a sentence about a skill you taught yourself or a task you completed by yourself.',
    examples: [
      UsageExample(
        situation: 'Learning',
        sentence: 'I taught myself how to play three chords on the guitar.',
        highlightedPronoun: 'myself',
        tip: 'The subject ("I") and receiver ("myself") are the same person.',
      ),
      UsageExample(
        situation: 'Teamwork',
        sentence: 'They painted the entire room themselves over the weekend.',
        highlightedPronoun: 'themselves',
        tip: 'Here "themselves" adds emphasis to show they did it without help.',
      ),
      UsageExample(
        situation: 'Polite Reminder',
        sentence: 'Please help yourselves to tea and snacks.',
        highlightedPronoun: 'yourselves',
        tip: 'Speaking to a group uses the plural form "yourselves".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'ref-1',
        topicId: 'reflexive',
        prompt: 'Choose the best pronoun: "She prepared ___ a quick breakfast."',
        options: ['her', 'herself', 'she', 'hers'],
        correctIndex: 1,
        explanation:
            'Because the subject "she" is also receiving the breakfast, use "herself".',
      ),
      PracticeQuestion(
        id: 'ref-2',
        topicId: 'reflexive',
        prompt: 'Choose the best pronoun: "We reminded ___ to bring reusable bags."',
        options: ['ourselves', 'ourself', 'us', 'ours'],
        correctIndex: 0,
        explanation:
            '"We" is plural, so the correct reflexive pronoun is "ourselves".',
      ),
      PracticeQuestion(
        id: 'ref-3',
        topicId: 'reflexive',
        prompt: 'Which word is NOT standard English?',
        options: ['himself', 'themselves', 'hisself', 'itself'],
        correctIndex: 2,
        explanation:
            'Always use "himself" and "themselves", never "hisself" or "theirselves".',
      ),
      PracticeQuestion(
        id: 'ref-4',
        topicId: 'reflexive',
        prompt: 'Choose the best pronoun: "The cat washed ___ on the sunny windowsill."',
        options: ['it', 'its', 'itself', 'themselves'],
        correctIndex: 2,
        explanation:
            'The cat is both doing and receiving the action, so use the singular reflexive pronoun "itself".',
      ),
    ],
  ),
  PronounTopic(
    id: 'demonstrative',
    title: 'Demonstrative Pronouns',
    subtitle: 'Point out specific things near or far',
    category: PronounCategory.pointingAndLinking,
    explanation:
        'Demonstrative pronouns point to particular people, places, or things. Think about two simple clues: is it one thing or many, and is it close to you or farther away? Near: "this" (one) and "these" (many). Far: "that" (one) and "those" (many).',
    commonPronouns: [
      'this',
      'that',
      'these',
      'those',
    ],
    keyRules: [
      'Use "this" (singular) and "these" (plural) for things close in space or happening right now.',
      'Use "that" (singular) and "those" (plural) for things farther away or in the past.',
      'When used as a pronoun, it replaces the noun and stands alone ("This is delicious").',
    ],
    commonMistake:
        'Pairing a singular pronoun with a plural verb, like "These is my keys." Match plural with plural: "These are my keys."',
    guidedPrompt:
        'Write a sentence pointing out something close to you ("this" or "these") and something farther away ("that" or "those").',
    examples: [
      UsageExample(
        situation: 'At a Cafe',
        sentence: 'This is the best iced coffee I have ever tried.',
        highlightedPronoun: 'This',
        tip: '"This" points to the single cup right in front of the speaker.',
      ),
      UsageExample(
        situation: 'Shopping',
        sentence: 'Are those on the top shelf available in medium?',
        highlightedPronoun: 'those',
        tip: '"those" refers to multiple items that are farther away.',
      ),
      UsageExample(
        situation: 'Organizing',
        sentence: 'These belong in the blue box, and that goes on the counter.',
        highlightedPronoun: 'These',
        tip: '"These" matches plural items nearby with the verb "belong".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'dem-1',
        topicId: 'demonstrative',
        prompt: 'You are holding several warm cookies. Which fits best? "___ are fresh!"',
        options: ['This', 'That', 'These', 'Those'],
        correctIndex: 2,
        explanation:
            'The cookies are plural and close to you, so "These" is the right choice.',
      ),
      PracticeQuestion(
        id: 'dem-2',
        topicId: 'demonstrative',
        prompt: 'Pointing to a single distant hill: "___ looks great for a hike."',
        options: ['This', 'That', 'These', 'Those'],
        correctIndex: 1,
        explanation:
            '"That" is singular and points to something farther away.',
      ),
      PracticeQuestion(
        id: 'dem-3',
        topicId: 'demonstrative',
        prompt: 'Which verb agrees with "Those"? "Those ___ my favorite sneakers."',
        options: ['is', 'was', 'are', 'be'],
        correctIndex: 2,
        explanation:
            '"Those" is plural, so pair it with the plural verb "are".',
      ),
      PracticeQuestion(
        id: 'dem-4',
        topicId: 'demonstrative',
        prompt: 'Holding one phone in your hand: "___ is much faster than my old one."',
        options: ['This', 'That', 'These', 'Those'],
        correctIndex: 0,
        explanation:
            'Since it is one item right in your hand (singular and near), use "This".',
      ),
    ],
  ),
  PronounTopic(
    id: 'interrogative',
    title: 'Interrogative Pronouns',
    subtitle: 'Ask clear everyday questions',
    category: PronounCategory.pointingAndLinking,
    explanation:
        'Interrogative pronouns start questions when you want to find out who, what, or which thing is involved. They take the place of the unknown answer until someone replies.',
    commonPronouns: [
      'who',
      'whom',
      'whose',
      'which',
      'what',
    ],
    keyRules: [
      'Use "who" for people doing the action, and "whom" when the person receives the action (usually formal).',
      'Use "whose" to ask about ownership ("Whose jacket is this?"). Do not confuse it with "who\'s" (who is).',
      'Use "which" when choosing from a small, known group, and "what" for open-ended choices.',
    ],
    commonMistake:
        'Confusing "whose" (ownership) with "who\'s" (short for "who is"). Try substituting "who is": if it sounds wrong, use "whose".',
    guidedPrompt:
        'Write a question you might ask a classmate or coworker using "who", "whose", "which", or "what".',
    examples: [
      UsageExample(
        situation: 'Lost & Found',
        sentence: 'Whose water bottle was left near the doorway?',
        highlightedPronoun: 'Whose',
        tip: '"Whose" asks about who owns the bottle.',
      ),
      UsageExample(
        situation: 'Ordering Food',
        sentence: 'Which would you prefer — the soup or the sandwich?',
        highlightedPronoun: 'Which',
        tip: 'There are two specific options, so "Which" is the natural choice.',
      ),
      UsageExample(
        situation: 'Meeting Someone',
        sentence: 'Who brought the homemade lemonade?',
        highlightedPronoun: 'Who',
        tip: '"Who" asks for the person who performed the action "brought".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'int-1',
        topicId: 'interrogative',
        prompt: 'Choose the right word: "___ keys are sitting on the hallway table?"',
        options: ["Who's", 'Whose', 'Whom', 'Which'],
        correctIndex: 1,
        explanation:
            'You are asking about ownership, so use "Whose" (not "Who\'s", which means "who is").',
      ),
      PracticeQuestion(
        id: 'int-2',
        topicId: 'interrogative',
        prompt: 'You have two routes home. Which asks about the choice best?',
        options: [
          'Who is faster?',
          'Which is faster?',
          'Whose is faster?',
          'Whom is faster?',
        ],
        correctIndex: 1,
        explanation:
            'Use "Which" when choosing between a limited, known set of options.',
      ),
      PracticeQuestion(
        id: 'int-3',
        topicId: 'interrogative',
        prompt: 'Choose the best pronoun: "___ called while I was in the shower?"',
        options: ['Who', 'Whose', 'What', 'Which'],
        correctIndex: 0,
        explanation:
            '"Who" asks about the person who did the action of calling.',
      ),
      PracticeQuestion(
        id: 'int-4',
        topicId: 'interrogative',
        prompt: 'Open-ended question: "___ do you want to eat for dinner tonight?"',
        options: ['Who', 'Whose', 'Whom', 'What'],
        correctIndex: 3,
        explanation:
            'Use "What" when the choice is open-ended and not restricted to a small known list.',
      ),
    ],
  ),
  PronounTopic(
    id: 'relative',
    title: 'Relative Pronouns',
    subtitle: 'Join two ideas smoothly into one sentence',
    category: PronounCategory.pointingAndLinking,
    explanation:
        'Relative pronouns link a descriptive clause back to a noun you just mentioned. Instead of saying two choppy sentences ("I met a baker. She owns a cafe."), you can connect them smoothly ("I met a baker who owns a cafe.").',
    commonPronouns: [
      'who',
      'whom',
      'whose',
      'which',
      'that',
    ],
    keyRules: [
      'Use "who" (or "that" casually) when describing people.',
      'Use "that" for essential details about things, and "which" (often after a comma) for extra, non-essential details.',
      'Use "whose" to show possession for people, animals, or things.',
    ],
    commonMistake:
        'Using "which" for people, such as "The teacher which helped me". Use "who" for people.',
    guidedPrompt:
        'Combine two short thoughts into one clear sentence using "who", "which", or "that".',
    examples: [
      UsageExample(
        situation: 'Storytelling',
        sentence: 'The neighbor who lent us a ladder lives two doors down.',
        highlightedPronoun: 'who',
        tip: '"who" connects the extra description directly to "The neighbor".',
      ),
      UsageExample(
        situation: 'Recommending',
        sentence: 'This is the book that kept me awake until midnight.',
        highlightedPronoun: 'that',
        tip: '"that" introduces essential info identifying which book.',
      ),
      UsageExample(
        situation: 'Adding Detail',
        sentence: 'My headphones, which I bought last year, still sound crisp.',
        highlightedPronoun: 'which',
        tip: 'Commas around the "which" clause show it is bonus information.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'rel-1',
        topicId: 'relative',
        prompt: 'Choose the best pronoun: "The artist ___ painted that mural grew up here."',
        options: ['which', 'who', 'what', 'whose'],
        correctIndex: 1,
        explanation:
            'Because "The artist" is a person doing the action, use "who".',
      ),
      PracticeQuestion(
        id: 'rel-2',
        topicId: 'relative',
        prompt: 'Choose the best pronoun: "She adopted a puppy ___ ears flop over."',
        options: ['who', 'which', 'whose', 'whom'],
        correctIndex: 2,
        explanation:
            '"whose" shows ownership (the puppy\'s ears).',
      ),
      PracticeQuestion(
        id: 'rel-3',
        topicId: 'relative',
        prompt: 'Choose the best pronoun: "The movie, ___ lasted three hours, had a great ending."',
        options: ['who', 'which', 'whom', 'whose'],
        correctIndex: 1,
        explanation:
            'For extra information about a thing placed between commas, use "which".',
      ),
      PracticeQuestion(
        id: 'rel-4',
        topicId: 'relative',
        prompt: 'Essential detail about a thing: "Here is the recipe ___ my aunt recommended."',
        options: ['who', 'whom', 'that', 'whose'],
        correctIndex: 2,
        explanation:
            '"that" introduces essential identifying information about a thing ("the recipe").',
      ),
    ],
  ),
  PronounTopic(
    id: 'indefinite',
    title: 'Indefinite Pronouns',
    subtitle: 'Refer to people or things in general',
    category: PronounCategory.special,
    explanation:
        'Indefinite pronouns talk about people or things without naming an exact person or amount. They are super useful when the specific identity is unknown, general, or applies to everyone in a group.',
    commonPronouns: [
      'someone',
      'anyone',
      'everyone',
      'nobody',
      'something',
      'nothing',
      'each',
      'many',
      'few',
      'several',
      'all',
    ],
    keyRules: [
      'Words ending in "-one", "-body", or "-thing" (everyone, nobody, something) always take a singular verb: "Everyone is ready."',
      '"Both", "few", "many", and "several" are plural and take a plural verb: "Many were invited."',
      'Words like "all", "some", and "most" can be singular or plural depending on what they refer to.',
    ],
    commonMistake:
        'Saying "Everyone have their own opinion." Even though it sounds like a group, "Everyone" is singular, so say "Everyone has..."',
    guidedPrompt:
        'Write an everyday sentence using an indefinite pronoun like "everyone", "someone", "nothing", or "several".',
    examples: [
      UsageExample(
        situation: 'At a Meeting',
        sentence: 'Everyone is welcome to share an idea before we decide.',
        highlightedPronoun: 'Everyone',
        tip: '"Everyone" is singular, so it pairs with "is" rather than "are".',
      ),
      UsageExample(
        situation: 'Finding Something',
        sentence: 'Someone left their umbrella beside the front desk.',
        highlightedPronoun: 'Someone',
        tip: 'We use "Someone" because we do not know which specific person left it.',
      ),
      UsageExample(
        situation: 'After an Event',
        sentence: 'Several arrived early to help set up the chairs.',
        highlightedPronoun: 'Several',
        tip: '"Several" refers to a plural group, so it pairs with the plural verb "arrived".',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'ind-1',
        topicId: 'indefinite',
        prompt: 'Choose the right verb: "Nobody ___ where the spare key is."',
        options: ['know', 'knows', 'knowing', 'are knowing'],
        correctIndex: 1,
        explanation:
            '"Nobody" is singular, so add "-s" to the present-tense verb: "knows".',
      ),
      PracticeQuestion(
        id: 'ind-2',
        topicId: 'indefinite',
        prompt: 'Choose the right pronoun: "___ of the volunteers signed up for Saturday."',
        options: ['Someone', 'Nobody', 'Many', 'Nothing'],
        correctIndex: 2,
        explanation:
            '"Many" naturally works with "of the volunteers" to show a plural number of people.',
      ),
      PracticeQuestion(
        id: 'ind-3',
        topicId: 'indefinite',
        prompt: 'Choose the right verb: "Everything in these boxes ___ fragile."',
        options: ['is', 'are', 'were', 'be'],
        correctIndex: 0,
        explanation:
            'Even though "boxes" is plural, the subject is "Everything" — which is always singular ("is").',
      ),
      PracticeQuestion(
        id: 'ind-4',
        topicId: 'indefinite',
        prompt: 'Choose the best pronoun: "Does ___ have a spare pen I can borrow?"',
        options: ['many', 'several', 'anyone', 'both'],
        correctIndex: 2,
        explanation:
            '"anyone" pairs cleanly with the singular verb "Does" to ask about an unspecified person.',
      ),
    ],
  ),
  PronounTopic(
    id: 'reciprocal',
    title: 'Reciprocal Pronouns',
    subtitle: 'Show actions shared back and forth',
    category: PronounCategory.special,
    explanation:
        'Reciprocal pronouns describe a mutual action — when two or more people do the exact same thing to or for one another. English keeps this simple with just two phrases: "each other" and "one another".',
    commonPronouns: [
      'each other',
      'one another',
    ],
    keyRules: [
      'Traditional grammar uses "each other" for two people and "one another" for three or more, though modern English accepts both.',
      'Reciprocal pronouns only work when the subject involves two or more people or things.',
      'Do not confuse them with reflexive pronouns: "They helped themselves" means each helped only themself; "They helped each other" means they traded help.',
    ],
    commonMistake:
        'Writing "eachother" as one word. It is always two separate words: "each other".',
    guidedPrompt:
        'Write a sentence describing how two friends or a team support or talk to each other.',
    examples: [
      UsageExample(
        situation: 'Friendship',
        sentence: 'The two sisters text each other every Sunday morning.',
        highlightedPronoun: 'each other',
        tip: 'Sister A texts Sister B, and Sister B texts Sister A — a mutual action.',
      ),
      UsageExample(
        situation: 'At School',
        sentence: 'Study group members quizzed one another before the exam.',
        highlightedPronoun: 'one another',
        tip: 'Three or more people sharing an action fits "one another" nicely.',
      ),
      UsageExample(
        situation: 'Sports',
        sentence: 'The players congratulated each other after the final whistle.',
        highlightedPronoun: 'each other',
        tip: 'Always write "each other" as two words.',
      ),
    ],
    questions: [
      PracticeQuestion(
        id: 'rec-1',
        topicId: 'reciprocal',
        prompt: 'What is the difference between "They helped each other" and "They helped themselves"?',
        options: [
          'They mean the exact same thing.',
          '"Each other" means mutual help; "themselves" means each helped only themself.',
          '"Each other" is only for one person.',
          '"Themselves" is always incorrect.',
        ],
        correctIndex: 1,
        explanation:
            'Reciprocal pronouns show give-and-take between people, while reflexive pronouns point back to the same person.',
      ),
      PracticeQuestion(
        id: 'rec-2',
        topicId: 'reciprocal',
        prompt: 'Choose the correctly spelled option: "We waved to ___ across the street."',
        options: ['eachother', 'each other', 'each-others', 'each others'],
        correctIndex: 1,
        explanation:
            '"each other" is always spelled as two separate words with no "s".',
      ),
      PracticeQuestion(
        id: 'rec-3',
        topicId: 'reciprocal',
        prompt: 'Which pronoun best fits a group of five teammates encouraging the whole team?',
        options: ['himself', 'one another', 'itself', 'mine'],
        correctIndex: 1,
        explanation:
            '"one another" clearly expresses a mutual action shared across a larger group.',
      ),
      PracticeQuestion(
        id: 'rec-4',
        topicId: 'reciprocal',
        prompt: 'Which sentence uses a reciprocal pronoun correctly?',
        options: [
          'He smiled at each other in the mirror.',
          'The two neighbors borrow tools from each other.',
          'I called one another yesterday.',
          'They waved to eachother across the park.',
        ],
        correctIndex: 1,
        explanation:
            'Reciprocal pronouns need two or more people sharing a mutual action, and "each other" is two separate words.',
      ),
    ],
  ),
];

/// Flat helper list used by Guided Practice to highlight detected pronouns.
final Set<String> kAllSingleWordPronouns = {
  for (final topic in kPronounTopics)
    for (final p in topic.commonPronouns)
      if (!p.contains(' ')) p.toLowerCase(),
};

/// Returns all known pronoun phrases for a specific topic, sorted longest-first.
List<String> pronounsForTopic(PronounTopic topic) {
  final list = [...topic.commonPronouns];
  list.sort((a, b) => b.length.compareTo(a.length));
  return list;
}

/// Builds a balanced, shuffled Mixed Pronoun Quiz spanning all 8 pronoun types.
PronounTopic buildMixedQuizTopic({
  int questionCount = 8,
  int? seed,
}) {
  final random = seed != null ? Random(seed) : Random();
  final pools = [
    for (final topic in kPronounTopics)
      ([...topic.questions]..shuffle(random)),
  ];

  final selected = <PracticeQuestion>[];
  var round = 0;
  while (selected.length < questionCount) {
    var addedThisRound = false;
    final poolOrder = List<int>.generate(pools.length, (i) => i)
      ..shuffle(random);
    for (final index in poolOrder) {
      if (selected.length >= questionCount) break;
      final pool = pools[index];
      if (round < pool.length) {
        selected.add(pool[round]);
        addedThisRound = true;
      }
    }
    if (!addedThisRound) break;
    round++;
  }

  selected.shuffle(random);

  return PronounTopic(
    id: 'mixed',
    title: 'Mixed Pronoun Quiz',
    subtitle: 'Practice all 8 pronoun types in one shuffled challenge',
    category: PronounCategory.core,
    explanation:
        'Test your everyday command of personal, possessive, reflexive, demonstrative, interrogative, relative, indefinite, and reciprocal pronouns with instant explanations.',
    commonPronouns: const ['I', 'mine', 'myself', 'this', 'who', 'each other'],
    keyRules: const [
      'Identify whether the pronoun replaces a person, shows ownership, points, links, or asks a question.',
      'Check singular vs plural agreement with the surrounding verb.',
    ],
    commonMistake:
        'Rushing past clues like commas, prepositions, or plural verbs — read the whole sentence once before picking.',
    guidedPrompt:
        'Write a short sentence using two different types of pronouns.',
    examples: const [],
    questions: selected,
  );
}
