import '../models/daily_exercise.dart';

/// Seven rotating daily practice sets (21 exercises) covering real-life grammar
/// fixes, everyday dialogues, and short communication prompts.
const List<DailyPracticeSet> kDailyPracticeSets = [
  DailyPracticeSet(
    dayNumber: 1,
    themeTitle: 'Clear Workplace Emails',
    focusSummary: 'Personal & reflexive pronouns in professional messages',
    exercises: [
      DailyExercise(
        id: 'd1-fix',
        title: 'Spot the Email Slip',
        situation: 'Team Update',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'personal',
        prompt: 'Pick the clearest sentence: "Me and Arjun reviewed the draft."',
        options: [
          'Arjun and I reviewed the draft.',
          'Arjun and myself reviewed the draft.',
          'Me and Arjun have reviewed the draft.',
        ],
        correctIndex: 0,
        explanation:
            'Because the pair is the subject doing the action "reviewed", use the subject pronoun "I" after the other person\'s name.',
        communicationTip:
            'Quick check: drop "Arjun and" — "I reviewed the draft" sounds right, while "Me reviewed" does not.',
      ),
      DailyExercise(
        id: 'd1-ctx',
        title: 'Polite Sign-Off Reply',
        situation: 'Client Message',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'reflexive',
        prompt:
            'Colleague: "Who should I send the final slides to?"\nWhich reply sounds most natural?',
        options: [
          'Please send them to Priya or myself.',
          'Please send them to Priya or me.',
          'Please send they to Priya or I.',
        ],
        correctIndex: 1,
        explanation:
            'After the preposition "to", use the object pronoun "me" (not "myself", unless you are also the subject "I").',
        communicationTip:
            'Using "me" instead of "myself" in emails sounds confident, clear, and natural.',
      ),
      DailyExercise(
        id: 'd1-write',
        title: 'Write a Quick Status Note',
        situation: 'Daily Stand-Up',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'personal',
        prompt:
            'Write a 1–2 sentence update explaining a task you and a teammate completed and who you shared it with.',
        targetPronouns: ['I', 'we', 'it', 'them', 'me', 'us'],
        sampleAnswer:
            'Maya and I finished the presentation slides, and we sent them to the manager for feedback.',
        explanation:
            'Pairing subject pronouns ("I", "we") with object pronouns ("them", "us") keeps work updates concise and easy to scan.',
        communicationTip:
            'Replace repeated project names with "it" or "them" on the second mention.',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 2,
    themeTitle: 'Ownership & Pointing Things Out',
    focusSummary: 'Possessive & demonstrative pronouns in daily errands',
    exercises: [
      DailyExercise(
        id: 'd2-fix',
        title: 'Fix the Apostrophe',
        situation: 'Office Desk',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'possessive',
        prompt: 'Choose the correctly written sentence:',
        options: [
          "The blue charger on the table is your's.",
          "The blue charger on the table is her's.",
          'The blue charger on the table is yours.',
        ],
        correctIndex: 2,
        explanation:
            'Possessive pronouns (yours, hers, ours, theirs) never take an apostrophe.',
        communicationTip:
            'Avoid adding "\'s" to pronouns when showing ownership — only nouns take possessive apostrophes.',
      ),
      DailyExercise(
        id: 'd2-ctx',
        title: 'At the Bakery Counter',
        situation: 'Shopping',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'demonstrative',
        prompt:
            'You are pointing across the room at a tray of croissants behind glass. What do you say?',
        options: [
          'Could I please get two of those?',
          'Could I please get two of this?',
          'Could I please get two of them?',
        ],
        correctIndex: 0,
        explanation:
            '"Those" correctly points to multiple items (plural) that are farther away.',
        communicationTip:
            'Use "this/these" for things within reach and "that/those" for items across the room.',
      ),
      DailyExercise(
        id: 'd2-write',
        title: 'Label Shared Items',
        situation: 'Home / Roommates',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'possessive',
        prompt:
            'Write a short, friendly message telling a roommate which item is yours and which one is theirs.',
        targetPronouns: ['mine', 'yours', 'ours', 'theirs', 'this', 'that'],
        sampleAnswer:
            'That blue mug by the sink is mine, and this green thermos is yours.',
        explanation:
            'Standalone possessive pronouns ("mine", "yours") let you point out ownership without repeating the object name.',
        communicationTip:
            'Combining pointing words ("this/that") with possessive pronouns keeps quick notes effortless.',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 3,
    themeTitle: 'Asking Better Questions',
    focusSummary: 'Interrogative & indefinite pronouns for clear conversations',
    exercises: [
      DailyExercise(
        id: 'd3-fix',
        title: 'Who\'s vs Whose',
        situation: 'Group Chat',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'interrogative',
        prompt: 'Pick the correct question about an umbrella left in the hallway:',
        options: [
          "Who's umbrella is still in the hallway?",
          'Whose umbrella is still in the hallway?',
          'Whom umbrella is still in the hallway?',
        ],
        correctIndex: 1,
        explanation:
            '"Whose" asks about ownership. "Who\'s" is short for "who is", which does not fit here.',
        communicationTip:
            'Always test by reading "who is" aloud. If it sounds awkward, spell it "whose".',
      ),
      DailyExercise(
        id: 'd3-ctx',
        title: 'Planning Lunch',
        situation: 'Team Chat',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'indefinite',
        prompt:
            'You want to check if the whole group agrees on noon. Which message is grammatically accurate?',
        options: [
          'Are everyone free at noon today?',
          'Is everyone free at noon today?',
          'Does everyone are free at noon today?',
        ],
        correctIndex: 1,
        explanation:
            'Indefinite pronouns ending in "-one" or "-body" (like "everyone") always take a singular verb ("Is").',
        communicationTip:
            'Remember: "everyone", "someone", and "nobody" sound plural, but grammar treats them as one unit.',
      ),
      DailyExercise(
        id: 'd3-write',
        title: 'Invite Input Kindly',
        situation: 'Meeting / Study Group',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'interrogative',
        prompt:
            'Write a polite question you could ask a group to choose between two meeting times or check who is bringing notes.',
        targetPronouns: ['who', 'which', 'what', 'whose', 'anyone', 'everyone'],
        sampleAnswer:
            'Which time works better for everyone — 3 PM or 4 PM, and does anyone want to take notes?',
        explanation:
            'Using "which" for known options and "anyone" for open volunteers makes group messages crisp and actionable.',
        communicationTip:
            'Specific questions get faster answers than vague ones like "What do people think?"',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 4,
    themeTitle: 'Smooth Storytelling',
    focusSummary: 'Relative & personal pronouns to connect ideas naturally',
    exercises: [
      DailyExercise(
        id: 'd4-fix',
        title: 'Describe People Naturally',
        situation: 'Casual Story',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'relative',
        prompt: 'Choose the best sentence to introduce a helpful mentor:',
        options: [
          'The mentor which helped me started her own studio.',
          'The mentor who helped me started her own studio.',
          'The mentor what helped me started her own studio.',
        ],
        correctIndex: 1,
        explanation:
            'Use "who" when referring to people; reserve "which" for objects, ideas, or animals.',
        communicationTip:
            'Using "who" joins two short sentences into one smooth, natural thought.',
      ),
      DailyExercise(
        id: 'd4-ctx',
        title: 'Recommending a Podcast',
        situation: 'Friends',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'relative',
        prompt:
            'A friend asks why you liked a podcast episode. Which reply flows best?',
        options: [
          'It is the episode that finally made history fun for me.',
          'It is the episode who finally made history fun for me.',
          'It is the episode whose finally made history fun for me.',
        ],
        correctIndex: 0,
        explanation:
            'Use "that" to introduce essential detail identifying which thing ("the episode") you mean.',
        communicationTip:
            'Combine short choppy facts with "that" or "which" to make recommendations engaging.',
      ),
      DailyExercise(
        id: 'd4-write',
        title: 'Recommend Something You Enjoyed',
        situation: 'Book / Movie Chat',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'relative',
        prompt:
            'Write one sentence recommending a book, show, or person you admire using "who", "which", or "that".',
        targetPronouns: ['who', 'which', 'that', 'whose'],
        sampleAnswer:
            'I watched a documentary that explained how coral reefs recover after storms.',
        explanation:
            'Relative pronouns connect extra details smoothly without forcing repetitive "It... It..." sentences.',
        communicationTip:
            'Aim to link two facts into one crisp sentence for stronger speaking rhythm.',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 5,
    themeTitle: 'Teamwork & Collaboration',
    focusSummary: 'Reciprocal & indefinite pronouns for supportive communication',
    exercises: [
      DailyExercise(
        id: 'd5-fix',
        title: 'Two Words, Not One',
        situation: 'Feedback Note',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'reciprocal',
        prompt: 'Select the correctly spelled sentence:',
        options: [
          'Our designers gave eachother quick feedback.',
          'Our designers gave each other quick feedback.',
          'Our designers gave each-other\'s quick feedback.',
        ],
        correctIndex: 1,
        explanation:
            '"each other" is always spelled as two separate words with no hyphen or apostrophe.',
        communicationTip:
            'Remember: mutual teamwork uses "each other" (two) or "one another" (group).',
      ),
      DailyExercise(
        id: 'd5-ctx',
        title: 'Clarify Mutual Support',
        situation: 'Sports / Team',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'reciprocal',
        prompt:
            'How do you say the teammates encouraged the rest of the group after a tough match?',
        options: [
          'They cheered themselves up after the match.',
          'They cheered one another up after the match.',
          'They cheered itself up after the match.',
        ],
        correctIndex: 1,
        explanation:
            '"one another" shows shared mutual encouragement across a team, rather than each person only cheering themselves.',
        communicationTip:
            'Swap "themselves" with "each other" or "one another" whenever the action goes back and forth.',
      ),
      DailyExercise(
        id: 'd5-write',
        title: 'Appreciate a Team Effort',
        situation: 'Thank-You Note',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'reciprocal',
        prompt:
            'Write a short note praising how a pair or group supported one another during a busy week.',
        targetPronouns: ['each other', 'one another', 'everyone', 'several'],
        sampleAnswer:
            'Everyone stepped in to help one another meet Friday\'s deadline calmly.',
        explanation:
            'Reciprocal pronouns spotlight collaboration and make appreciation notes feel warm and specific.',
        communicationTip:
            'Mentioning mutual help builds trust faster than generic praise like "Good job".',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 6,
    themeTitle: 'Confident Everyday Speaking',
    focusSummary: 'Reflexive & personal pronouns without stiff phrasing',
    exercises: [
      DailyExercise(
        id: 'd6-fix',
        title: 'Avoid Non-Standard Forms',
        situation: 'Conversation',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'reflexive',
        prompt: 'Which sentence uses standard English?',
        options: [
          'He built the bookshelf all by hisself.',
          'They organized the charity drive theirselves.',
          'She built the bookshelf all by herself.',
        ],
        correctIndex: 2,
        explanation:
            'Standard reflexive forms are "himself", "herself", and "themselves" — never "hisself" or "theirselves".',
        communicationTip:
            'If unsure, listen for the standard pattern: "him/her/them" + "-self/-selves".',
      ),
      DailyExercise(
        id: 'd6-ctx',
        title: 'Hosting Guests',
        situation: 'Home Gathering',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'reflexive',
        prompt:
            'You are welcoming three friends to snacks on the table. Which line sounds warmest and most accurate?',
        options: [
          'Please help yourself to tea and snacks.',
          'Please help yourselves to tea and snacks.',
          'Please help youself to tea and snacks.',
        ],
        correctIndex: 1,
        explanation:
            'When speaking directly to multiple people, use the plural reflexive form "yourselves".',
        communicationTip:
            'Matching "-self" (one person) and "-selves" (a group) keeps polite phrases effortless.',
      ),
      DailyExercise(
        id: 'd6-write',
        title: 'Share a Small Win',
        situation: 'Personal Reflection',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'reflexive',
        prompt:
            'Write one sentence about something you figured out, repaired, or practiced by yourself recently.',
        targetPronouns: ['myself', 'yourself', 'himself', 'herself', 'ourselves'],
        sampleAnswer:
            'I taught myself how to make crispy dosas from scratch this weekend.',
        explanation:
            'Reflexive pronouns add pride and clarity when the subject did the action independently.',
        communicationTip:
            'Keep "myself" for real reflexive or emphatic moments — not as a substitute for "me".',
      ),
    ],
  ),
  DailyPracticeSet(
    dayNumber: 7,
    themeTitle: 'Sharp Grammar Refresh',
    focusSummary: 'Quick review across possessive, indefinite & relative pronouns',
    exercises: [
      DailyExercise(
        id: 'd7-fix',
        title: 'Subject-Verb Agreement',
        situation: 'Notice Board',
        kind: DailyExerciseKind.fixSentence,
        topicId: 'indefinite',
        prompt: 'Pick the sentence with correct verb agreement:',
        options: [
          'Nobody know the new Wi-Fi password yet.',
          'Nobody knows the new Wi-Fi password yet.',
          'Nobody are knowing the new Wi-Fi password yet.',
        ],
        correctIndex: 1,
        explanation:
            '"Nobody" is singular, so pair it with the singular present-tense verb "knows".',
        communicationTip:
            'Treat "no one", "nobody", "nothing", and "everything" as singular ("is/has/knows").',
      ),
      DailyExercise(
        id: 'd7-ctx',
        title: 'Comparing Two Options',
        situation: 'Phone Call',
        kind: DailyExerciseKind.chooseInContext,
        topicId: 'possessive',
        prompt:
            'A friend says, "I can\'t tell which suitcase is yours." Which reply is clearest?',
        options: [
          'Ours is the navy one with the orange tag.',
          'Our is the navy one with the orange tag.',
          'Us is the navy one with the orange tag.',
        ],
        correctIndex: 0,
        explanation:
            '"Ours" stands alone at the start of the sentence as the subject referring to "our suitcase".',
        communicationTip:
            'If no noun follows the word, pick the standalone possessive form: "mine", "yours", "ours", "theirs".',
      ),
      DailyExercise(
        id: 'd7-write',
        title: 'Everyday Clarity Challenge',
        situation: 'Mini Recap',
        kind: DailyExerciseKind.communicationPrompt,
        topicId: 'personal',
        prompt:
            'Write 1–2 sentences summarizing your week using at least two different pronoun types (for example, "everyone" and "each other").',
        targetPronouns: [
          'I',
          'we',
          'everyone',
          'each other',
          'mine',
          'that',
          'who',
        ],
        sampleAnswer:
            'Everyone in my study group helped each other prepare, and I feel proud of the progress we made.',
        explanation:
            'Blending pronouns naturally eliminates clunky repetition and makes both speech and writing flow.',
        communicationTip:
            'Read your sentence aloud once — if you never repeat the same noun unnecessarily, it flows well!',
      ),
    ],
  ),
];

/// Formats a DateTime as `YYYY-MM-DD` for consistent offline daily tracking.
String formatDailyKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Deterministic index (0–6) pointing to today's daily practice set.
int dailySetIndexForDate(DateTime date) {
  final daySeed = date.year * 366 + date.month * 31 + date.day;
  return daySeed % kDailyPracticeSets.length;
}
