import '../models/conversation_lesson.dart';

/// Four real-life situation categories requested for conversation practice.
enum SituationKind {
  school('School'),
  home('Home'),
  workplace('Workplace'),
  social('Social');

  const SituationKind(this.label);

  final String label;
}

class SituationConversation {
  const SituationConversation({
    required this.id,
    required this.situation,
    required this.title,
    required this.setting,
    required this.pronounFocus,
    required this.lines,
    required this.replyChallenge,
  });

  final String id;
  final SituationKind situation;
  final String title;
  final String setting;
  final List<String> pronounFocus;
  final List<DialogueLine> lines;
  final ConversationReplyChallenge replyChallenge;
}

const List<SituationConversation> kSituationConversations = [
  SituationConversation(
    id: 'sit-school',
    situation: SituationKind.school,
    title: 'Group Science Project',
    setting: 'School Library',
    pronounFocus: ['Personal', 'Possessive'],
    lines: [
      DialogueLine(
        speaker: 'Classmate',
        text: 'Did you and Leo finish the poster yet?',
        highlightedPronouns: ['you'],
        pronounNote: '"you" addresses the listener directly.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Yes! Leo and I finished it, and the teacher praised us.',
        highlightedPronouns: ['I', 'it', 'us'],
        isRightAligned: true,
        pronounNote: '"I" is the subject; "it" and "us" are object pronouns.',
      ),
      DialogueLine(
        speaker: 'Classmate',
        text: 'Whose markers are these? Are they yours?',
        highlightedPronouns: ['Whose', 'these', 'they', 'yours'],
        pronounNote: '"yours" stands alone without repeating "markers".',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'Your partner asks who should present first. Pick the clearest reply:',
      options: [
        'Me and Leo will start.',
        'Leo and I will start.',
        'Leo and myself will start.',
      ],
      correctIndex: 1,
      explanation: 'Use the subject pronoun "I" after your partner\'s name.',
    ),
  ),
  SituationConversation(
    id: 'sit-home',
    situation: SituationKind.home,
    title: 'Weekend Chores at Home',
    setting: 'Kitchen & Living Room',
    pronounFocus: ['Possessive', 'Reflexive'],
    lines: [
      DialogueLine(
        speaker: 'Parent',
        text: 'Everyone needs to tidy their own room before lunch.',
        highlightedPronouns: ['Everyone', 'their'],
        pronounNote: '"Everyone" addresses the whole family smoothly.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'I already cleaned mine, and Maya made breakfast herself.',
        highlightedPronouns: ['I', 'mine', 'herself'],
        isRightAligned: true,
        pronounNote: '"mine" replaces "my room"; "herself" emphasizes Maya did it alone.',
      ),
      DialogueLine(
        speaker: 'Parent',
        text: 'Thank you both for helping each other out!',
        highlightedPronouns: ['you', 'each other'],
        pronounNote: '"each other" shows mutual help between two people.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'Your sibling asks if the jacket on the chair belongs to you:',
      options: [
        'No, that one is her\'s.',
        'No, that one is hers.',
        'No, that one is she.',
      ],
      correctIndex: 1,
      explanation: 'Possessive "hers" stands alone and never takes an apostrophe.',
    ),
  ),
  SituationConversation(
    id: 'sit-workplace',
    situation: SituationKind.workplace,
    title: 'Client Call Follow-Up',
    setting: 'Workplace Meeting',
    pronounFocus: ['Personal', 'Relative'],
    lines: [
      DialogueLine(
        speaker: 'Manager',
        text: 'Who is the colleague who updated the client proposal?',
        highlightedPronouns: ['Who', 'who'],
        pronounNote: '"who" links "colleague" to the action "updated".',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Priya updated it, and she sent the summary to Tom and me.',
        highlightedPronouns: ['it', 'she', 'me'],
        isRightAligned: true,
        pronounNote: 'Use object pronoun "me" after the preposition "to".',
      ),
      DialogueLine(
        speaker: 'Manager',
        text: 'Great, please forward it to them before 3 PM.',
        highlightedPronouns: ['it', 'them'],
        pronounNote: '"them" replaces "the clients" cleanly.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'A teammate asks where to send the feedback notes:',
      options: [
        'Please send them to Priya or me.',
        'Please send them to Priya or I.',
        'Please send they to Priya or myself.',
      ],
      correctIndex: 0,
      explanation: 'After "to", always use the object pronoun "me".',
    ),
  ),
  SituationConversation(
    id: 'sit-social',
    situation: SituationKind.social,
    title: 'Meeting Friends at the Park',
    setting: 'Social Hangout',
    pronounFocus: ['Demonstrative', 'Indefinite'],
    lines: [
      DialogueLine(
        speaker: 'Friend',
        text: 'Look at those food trucks across the lawn—which one looks good?',
        highlightedPronouns: ['those', 'which'],
        pronounNote: '"those" points to plural trucks farther away.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'These tacos right here are amazing. Did anybody else try them?',
        highlightedPronouns: ['These', 'anybody', 'them'],
        isRightAligned: true,
        pronounNote: '"These" points to items close by; "anybody" asks generally.',
      ),
      DialogueLine(
        speaker: 'Friend',
        text: 'Let\'s grab a bench where everyone can sit together.',
        highlightedPronouns: ['everyone'],
        pronounNote: '"everyone" takes a singular verb and includes the whole group.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'You are holding a new board game and introducing it to friends:',
      options: [
        'Those is my favorite game.',
        'This is my favorite game.',
        'Them is my favorite game.',
      ],
      correctIndex: 1,
      explanation: 'Use "This" for a single item you are holding right now.',
    ),
  ),
];
