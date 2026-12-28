import 'package:flutter/material.dart';

import '../models/tutorial_slide.dart';

/// Seven colorful, beginner-friendly visual slides explaining pronouns from scratch.
const List<TutorialSlide> kBeginnerTutorialSlides = [
  TutorialSlide(
    id: 'intro',
    stepLabel: 'Step 1 of 7',
    title: 'What Is a Pronoun?',
    subtitle: 'A friendly shortcut word for a noun!',
    explanation:
        'A noun names a person, place, or thing. A pronoun steps in to take the noun\'s place so speaking and writing feel light and easy.',
    accentColor: Color(0xFF2563EB),
    icon: Icons.auto_awesome_rounded,
    swaps: [
      PronounSwapPair(before: 'Maya', after: 'she', caption: 'person'),
      PronounSwapPair(before: 'Leo', after: 'he', caption: 'person'),
      PronounSwapPair(before: 'the ball', after: 'it', caption: 'thing'),
      PronounSwapPair(before: 'kids', after: 'they', caption: 'group'),
    ],
    examples: [
      TutorialExample(
        label: 'Easy Example',
        sentence: 'Maya loves painting. She paints every day.',
        focusWord: 'She',
      ),
    ],
    quickTip: 'Think of pronouns as helpful stand-ins on a team!',
  ),
  TutorialSlide(
    id: 'why',
    stepLabel: 'Step 2 of 7',
    title: 'Why Do We Use Them?',
    subtitle: 'Say goodbye to repeating the same name.',
    explanation:
        'Without pronouns, sentences sound clunky and repetitive. One tiny swap makes your English sound smooth and natural right away.',
    accentColor: Color(0xFF7C3AED),
    icon: Icons.compare_arrows_rounded,
    comparison: TutorialComparison(
      beforeSentence:
          'Sam lost Sam\'s keys, so Sam asked Sam\'s sister to help Sam.',
      afterSentence:
          'Sam lost his keys, so he asked his sister to help him.',
      takeaway: 'Same meaning — way easier to read and say!',
    ),
    examples: [
      TutorialExample(
        label: 'Say It Out Loud',
        sentence: 'I bought apples because they looked fresh.',
        focusWord: 'they',
      ),
    ],
    quickTip: 'Name the person or thing once, then let pronouns carry the rest.',
  ),
  TutorialSlide(
    id: 'personal',
    stepLabel: 'Step 3 of 7',
    title: 'Doers vs. Receivers',
    subtitle: 'Personal pronouns change spot in a sentence.',
    explanation:
        'Use the "Doer" form before the action word (verb). Use the "Receiver" form after the action word or words like "to", "for", and "with".',
    accentColor: Color(0xFF059669),
    icon: Icons.people_alt_rounded,
    swaps: [
      PronounSwapPair(before: 'I (doer)', after: 'me (receiver)'),
      PronounSwapPair(before: 'he (doer)', after: 'him (receiver)'),
      PronounSwapPair(before: 'she (doer)', after: 'her (receiver)'),
      PronounSwapPair(before: 'we (doer)', after: 'us (receiver)'),
      PronounSwapPair(before: 'they (doer)', after: 'them (receiver)'),
    ],
    examples: [
      TutorialExample(
        label: 'Doer First',
        sentence: 'She waved at the friendly puppy.',
        focusWord: 'She',
      ),
      TutorialExample(
        label: 'Receiver After',
        sentence: 'The teacher smiled at us.',
        focusWord: 'us',
      ),
    ],
    quickTip: 'Test tricky pairs by reading just the pronoun: "Help me" (not "Help I").',
  ),
  TutorialSlide(
    id: 'possessive',
    stepLabel: 'Step 4 of 7',
    title: 'Who Owns It?',
    subtitle: 'Possessive pronouns show ownership in one word.',
    explanation:
        'Words like "mine", "yours", "his", "hers", "ours", and "theirs" replace BOTH the owner and the item — and they never need an apostrophe!',
    accentColor: Color(0xFFD97706),
    icon: Icons.card_giftcard_rounded,
    swaps: [
      PronounSwapPair(before: 'my bag', after: 'mine'),
      PronounSwapPair(before: 'your cup', after: 'yours'),
      PronounSwapPair(before: 'her hat', after: 'hers'),
      PronounSwapPair(before: 'our home', after: 'ours'),
      PronounSwapPair(before: 'their bike', after: 'theirs'),
    ],
    examples: [
      TutorialExample(
        label: 'Short & Sweet',
        sentence: 'This umbrella is mine, and that one is yours.',
        focusWord: 'mine',
      ),
    ],
    quickTip: 'No apostrophe ever: write "hers", "ours", and "theirs".',
  ),
  TutorialSlide(
    id: 'pointing-asking',
    stepLabel: 'Step 5 of 7',
    title: 'Pointing & Asking',
    subtitle: 'Show near or far, and ask simple questions.',
    explanation:
        'Use "this" (1) and "these" (many) for things close to you. Use "that" (1) and "those" (many) for things far away. Ask questions with "who", "what", "which", and "whose".',
    accentColor: Color(0xFF0891B2),
    icon: Icons.touch_app_rounded,
    swaps: [
      PronounSwapPair(before: 'Near · 1', after: 'this'),
      PronounSwapPair(before: 'Near · 2+', after: 'these'),
      PronounSwapPair(before: 'Far · 1', after: 'that'),
      PronounSwapPair(before: 'Far · 2+', after: 'those'),
      PronounSwapPair(before: 'Owner?', after: 'whose'),
      PronounSwapPair(before: 'Choice?', after: 'which'),
    ],
    examples: [
      TutorialExample(
        label: 'Near Me',
        sentence: 'These are my favorite snacks!',
        focusWord: 'These',
      ),
      TutorialExample(
        label: 'Quick Question',
        sentence: 'Whose shoes are by the door?',
        focusWord: 'Whose',
      ),
    ],
    quickTip: '"Whose" asks who owns it; "Who\'s" is short for "who is".',
  ),
  TutorialSlide(
    id: 'mirror-team',
    stepLabel: 'Step 6 of 7',
    title: 'Mirror & Team Words',
    subtitle: 'Reflexive points back; reciprocal goes both ways.',
    explanation:
        'Use "-self / -selves" when the action bounces back to the same person like a mirror. Use "each other" or "one another" when people share an action.',
    accentColor: Color(0xFFE11D48),
    icon: Icons.swap_horiz_rounded,
    swaps: [
      PronounSwapPair(before: 'Mirror (I)', after: 'myself'),
      PronounSwapPair(before: 'Mirror (we)', after: 'ourselves'),
      PronounSwapPair(before: 'Mirror (they)', after: 'themselves'),
      PronounSwapPair(before: '2 people', after: 'each other'),
      PronounSwapPair(before: 'Group (3+)', after: 'one another'),
    ],
    examples: [
      TutorialExample(
        label: 'Mirror Action',
        sentence: 'I taught myself how to ride a bike.',
        focusWord: 'myself',
      ),
      TutorialExample(
        label: 'Shared Action',
        sentence: 'The sisters always help each other.',
        focusWord: 'each other',
      ),
    ],
    quickTip: '"Each other" is ALWAYS two separate words!',
  ),
  TutorialSlide(
    id: 'linking-general',
    stepLabel: 'Step 7 of 7',
    title: 'Linkers & General Words',
    subtitle: 'Join ideas and talk about anyone in a group.',
    explanation:
        'Relative pronouns ("who", "which", "that") glue extra details onto a noun. Indefinite pronouns ("someone", "everyone", "nobody") talk about people in general.',
    accentColor: Color(0xFF4F46E5),
    icon: Icons.link_rounded,
    comparison: TutorialComparison(
      beforeSentence: 'I met a baker. The baker makes fresh bread.',
      afterSentence: 'I met a baker who makes fresh bread.',
      takeaway: '"who" links two short thoughts into one smooth sentence!',
    ),
    swaps: [
      PronounSwapPair(before: 'Person link', after: 'who'),
      PronounSwapPair(before: 'Thing link', after: 'that / which'),
      PronounSwapPair(before: 'All (singular)', after: 'everyone'),
      PronounSwapPair(before: 'No one', after: 'nobody'),
    ],
    examples: [
      TutorialExample(
        label: 'Friendly Rule',
        sentence: 'Everyone is ready for the trip!',
        focusWord: 'Everyone',
      ),
    ],
    quickTip: 'Words ending in "-one" or "-body" use singular verbs like "is" and "knows".',
  ),
];

/// Three gentle beginner warm-up questions shown after the 7 visual slides.
const List<TutorialWarmupQuestion> kTutorialWarmupQuestions = [
  TutorialWarmupQuestion(
    prompt: 'Which word can replace "the red car"?',
    options: ['he', 'it', 'we', 'mine'],
    correctIndex: 1,
    explanation: 'A car is a single object, so we replace it with "it".',
  ),
  TutorialWarmupQuestion(
    prompt: 'You are holding one apple right in your hand. Say: "___ is sweet!"',
    options: ['Those', 'That', 'This', 'These'],
    correctIndex: 2,
    explanation: 'Use "This" for one thing that is right next to you.',
  ),
  TutorialWarmupQuestion(
    prompt: 'Fill in the blank: "That blue pencil is ___."',
    options: ['my', 'mine', 'me', 'I'],
    correctIndex: 1,
    explanation: '"mine" stands all by itself to show ownership.',
  ),
];
