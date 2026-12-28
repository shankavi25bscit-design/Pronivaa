import '../models/conversation_lesson.dart';

/// Six realistic everyday conversations showing how pronouns sound natural
/// in cafes, workplaces, friendships, social events, travel, and group chats.
const List<ConversationLesson> kConversationLessons = [
  ConversationLesson(
    id: 'cafe-order',
    title: 'Ordering at a Cafe',
    setting: 'Coffee Counter',
    category: ConversationCategory.dailyLife,
    summary: 'Point clearly at menu items and talk about your order smoothly.',
    pronounTypes: ['Demonstrative', 'Personal'],
    lines: [
      DialogueLine(
        speaker: 'Barista',
        text: 'Hi! What can I get for you today?',
        highlightedPronouns: ['What', 'I', 'you'],
        pronounNote: '"I" is the speaker doing the action; "you" receives it.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Could I have two of those blueberry muffins behind the glass?',
        highlightedPronouns: ['I', 'those'],
        isRightAligned: true,
        pronounNote:
            '"those" points to plural muffins that are farther away behind the counter.',
      ),
      DialogueLine(
        speaker: 'Barista',
        text: 'Sure! Would you like them warmed up?',
        highlightedPronouns: ['you', 'them'],
        pronounNote:
            '"them" replaces "two blueberry muffins" so the barista does not repeat it.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Yes, please. And is this the oat milk latte?',
        highlightedPronouns: ['this'],
        isRightAligned: true,
        pronounNote: '"this" points to one cup right in front of you.',
      ),
      DialogueLine(
        speaker: 'Barista',
        text: 'It is! I just made it fresh for you.',
        highlightedPronouns: ['It', 'I', 'it', 'you'],
        pronounNote: '"It" stands in for the latte without repeating its name.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt:
          'You are picking up a single cookie sitting right beside your hand. How do you ask about it?',
      options: [
        'Is this gluten-free?',
        'Are those gluten-free?',
        'Is they gluten-free?',
      ],
      correctIndex: 0,
      explanation:
          'Use "this" for one item that is close to you, paired with the singular verb "is".',
    ),
    naturalTip:
        'In cafes, match distance and number: "this/these" for close trays, "that/those" for shelves behind the counter.',
  ),
  ConversationLesson(
    id: 'team-checkin',
    title: 'Quick Team Check-In',
    setting: 'Office Stand-Up',
    category: ConversationCategory.workAndStudy,
    summary: 'Share updates politely using clear personal and reflexive pronouns.',
    pronounTypes: ['Personal', 'Reflexive'],
    lines: [
      DialogueLine(
        speaker: 'Manager',
        text: 'How did everyone do with the client deck yesterday?',
        highlightedPronouns: ['everyone'],
        pronounNote: '"everyone" asks the whole team in one friendly word.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Maya and I finished the slides, and we emailed them to the team.',
        highlightedPronouns: ['I', 'we', 'them'],
        isRightAligned: true,
        pronounNote:
            'Always put the other person first and use subject pronoun "I" before the verb.',
      ),
      DialogueLine(
        speaker: 'Manager',
        text: 'Great! Did you fix the chart formatting yourselves?',
        highlightedPronouns: ['you', 'yourselves'],
        pronounNote:
            'Speaking to more than one person takes the plural form "yourselves".',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Yes, we updated it ourselves so it reads clearly on phones.',
        highlightedPronouns: ['we', 'it', 'ourselves'],
        isRightAligned: true,
        pronounNote:
            '"ourselves" emphasizes that the team handled the update directly.',
      ),
      DialogueLine(
        speaker: 'Manager',
        text: 'Awesome — please copy Priya and me on the final reply.',
        highlightedPronouns: ['me'],
        pronounNote:
            'Use "me" (not "myself") after the verb when you are simply receiving the action.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'A teammate asks who should review the notes. Which reply sounds most natural and accurate?',
      options: [
        'Please send them to Leo and myself.',
        'Please send them to Leo and me.',
        'Please send they to Leo and I.',
      ],
      correctIndex: 1,
      explanation:
          'After "to", use the object pronoun "me". Skip "myself" unless the subject of the sentence is also "I".',
    ),
    naturalTip:
        'Test work emails fast by removing the other person\'s name: "Copy me on the reply" sounds right immediately.',
  ),
  ConversationLesson(
    id: 'borrowed-item',
    title: 'Returning a Borrowed Item',
    setting: 'Hallway / Home',
    category: ConversationCategory.social,
    summary: 'Talk about who owns what smoothly without repeating nouns.',
    pronounTypes: ['Possessive', 'Interrogative'],
    lines: [
      DialogueLine(
        speaker: 'Rohan',
        text: 'Hey! Whose umbrella is drying near the doorway?',
        highlightedPronouns: ['Whose'],
        pronounNote:
            '"Whose" asks about ownership — never confuse it with "Who\'s" (who is).',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'The navy one is mine. I think the green one is hers.',
        highlightedPronouns: ['mine', 'I', 'hers'],
        isRightAligned: true,
        pronounNote:
            '"mine" and "hers" replace "my umbrella" and "her umbrella" with no apostrophe.',
      ),
      DialogueLine(
        speaker: 'Rohan',
        text: 'Oh, and I still have your charger from study night.',
        highlightedPronouns: ['I'],
        pronounNote: '"I" is the subject; "your" sits before the noun "charger".',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Thanks! Keep it until Friday — I brought a spare of mine.',
        highlightedPronouns: ['it', 'I', 'mine'],
        isRightAligned: true,
        pronounNote: '"it" replaces "charger" and "mine" stands alone smoothly.',
      ),
      DialogueLine(
        speaker: 'Rohan',
        text: 'Life-saver! Wait — which notebook belongs to Sam?',
        highlightedPronouns: ['which'],
        pronounNote:
            '"which" is ideal when choosing between a small, visible set of notebooks.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'That blue one is his, and the yellow one is ours.',
        highlightedPronouns: ['That', 'his', 'ours'],
        isRightAligned: true,
        pronounNote:
            '"ours" replaces "our notebook" without needing an apostrophe.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt:
          'You find a pair of sunglasses on the bench and want to ask your friends who owns them.',
      options: [
        "Who's sunglasses are these?",
        'Whose sunglasses are these?',
        'Whom sunglasses are these?',
      ],
      correctIndex: 1,
      explanation:
          'Use "Whose" for ownership. If "who is" sounds wrong in the sentence ("Who is sunglasses?"), it must be "Whose".',
    ),
    naturalTip:
        'Once you already mentioned the object (umbrella, charger, keys), switch to "mine / yours / hers / ours / theirs" to sound effortless.',
  ),
  ConversationLesson(
    id: 'introducing-friend',
    title: 'Introducing a Friend',
    setting: 'Evening Gathering',
    category: ConversationCategory.social,
    summary: 'Connect friendly descriptions naturally with relative pronouns.',
    pronounTypes: ['Relative', 'Personal'],
    lines: [
      DialogueLine(
        speaker: 'You',
        text: 'Ananya, this is Diego — the friend who runs the weekend book club.',
        highlightedPronouns: ['this', 'who'],
        isRightAligned: true,
        pronounNote:
            '"this" introduces someone standing right beside you; "who" describes a person.',
      ),
      DialogueLine(
        speaker: 'Ananya',
        text: 'Nice to meet you, Diego! Is that the club that meets by the park?',
        highlightedPronouns: ['you', 'that', 'that'],
        pronounNote:
            'The second "that" links the essential detail identifying which club.',
      ),
      DialogueLine(
        speaker: 'Diego',
        text: 'Yes! We just read a mystery novel, which everyone loved.',
        highlightedPronouns: ['We', 'which', 'everyone'],
        pronounNote:
            'After a comma, "which" adds bonus extra information about the novel.',
      ),
      DialogueLine(
        speaker: 'Ananya',
        text: 'I met someone whose sister goes to it every Saturday.',
        highlightedPronouns: ['I', 'someone', 'whose', 'it'],
        pronounNote: '"whose" shows connection (the sister of that person).',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'You should come next week — they always welcome new readers.',
        highlightedPronouns: ['You', 'they'],
        isRightAligned: true,
        pronounNote: '"they" refers back to the members of the book club.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'How do you smoothly connect "That is the baker" + "She taught me sourdough"?',
      options: [
        'That is the baker which taught me sourdough.',
        'That is the baker who taught me sourdough.',
        'That is the baker what taught me sourdough.',
      ],
      correctIndex: 1,
      explanation:
          'Always use "who" (not "which") when linking a descriptive clause to a person.',
    ),
    naturalTip:
        'Using "who" and "that" stops you from telling stories in choppy pairs like "I met a chef. He moved here."',
  ),
  ConversationLesson(
    id: 'asking-directions',
    title: 'Asking for Directions',
    setting: 'City Street',
    category: ConversationCategory.travel,
    summary: 'Navigate new places clearly with pointing and indefinite pronouns.',
    pronounTypes: ['Demonstrative', 'Indefinite'],
    lines: [
      DialogueLine(
        speaker: 'You',
        text: 'Excuse me — does anyone know if the metro station is close?',
        highlightedPronouns: ['me', 'anyone'],
        isRightAligned: true,
        pronounNote:
            '"anyone" pairs with the singular verb "does" when asking strangers generally.',
      ),
      DialogueLine(
        speaker: 'Local',
        text: 'Yes! Walk toward that tall glass building on the corner.',
        highlightedPronouns: ['that'],
        pronounNote: '"that" points to a single landmark farther down the street.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Oh, I see it! Should I take these stairs by the crosswalk?',
        highlightedPronouns: ['I', 'it', 'I', 'these'],
        isRightAligned: true,
        pronounNote:
            '"these" refers to plural stairs right next to where you are standing.',
      ),
      DialogueLine(
        speaker: 'Local',
        text: 'Take those on the left instead — they go straight to the ticket hall.',
        highlightedPronouns: ['those', 'they'],
        pronounNote:
            '"those" points to the farther set of stairs, and "they" avoids repeating "stairs".',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Thank you so much! Everything is easy to spot now.',
        highlightedPronouns: ['you', 'Everything'],
        isRightAligned: true,
        pronounNote:
            '"Everything" is always singular, so pair it with "is" rather than "are".',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'You want to check whether the buses near the far corner are running. Which fits best?',
      options: [
        'Is everyone sure this go downtown?',
        'Do those go straight to the station?',
        'Do this go straight to the station?',
      ],
      correctIndex: 1,
      explanation:
          'Multiple buses farther away take the plural demonstrative pronoun "those" with the verb "Do".',
    ),
    naturalTip:
        'When traveling, "someone", "anyone", and "everything" keep polite questions short — just remember they take singular verbs.',
  ),
  ConversationLesson(
    id: 'group-dinner',
    title: 'Planning a Group Dinner',
    setting: 'Friends Group Chat',
    category: ConversationCategory.dailyLife,
    summary: 'Coordinate plans warmly with indefinite and reciprocal pronouns.',
    pronounTypes: ['Indefinite', 'Reciprocal'],
    lines: [
      DialogueLine(
        speaker: 'Tariq',
        text: 'Is everyone free for dinner this Saturday at seven?',
        highlightedPronouns: ['everyone'],
        pronounNote:
            'Even though a group chat has many people, "everyone" takes the singular verb "Is".',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'I am in! Several of us talked about trying the new noodle spot.',
        highlightedPronouns: ['I', 'Several', 'us'],
        isRightAligned: true,
        pronounNote: '"Several" refers to a plural subset of the group.',
      ),
      DialogueLine(
        speaker: 'Meera',
        text: 'Count me in too. Nobody has tried it yet, right?',
        highlightedPronouns: ['me', 'Nobody', 'it'],
        pronounNote:
            '"Nobody" is singular, so it pairs cleanly with "has" (not "have").',
      ),
      DialogueLine(
        speaker: 'Tariq',
        text: 'Right! Let us remind one another on Friday afternoon.',
        highlightedPronouns: ['us', 'one another'],
        pronounNote:
            '"one another" expresses a shared, mutual reminder across three or more friends.',
      ),
      DialogueLine(
        speaker: 'You',
        text: 'Perfect — we can split the dishes with each other once we get there.',
        highlightedPronouns: ['we', 'each other', 'we'],
        isRightAligned: true,
        pronounNote:
            '"each other" is always written as two separate words.',
      ),
    ],
    replyChallenge: ConversationReplyChallenge(
      prompt: 'You want to tell the group chat that the team will share rides back and forth. Pick the clearest line:',
      options: [
        'We can give eachother rides home.',
        'We can give one another rides home.',
        'We can give himself rides home.',
      ],
      correctIndex: 1,
      explanation:
          '"one another" highlights mutual help across a group (and "each other" is never spelled as one word).',
    ),
    naturalTip:
        'In group chats, swap "everybody / nobody" with singular verbs ("is / has / knows") and use "each other" / "one another" for shared plans.',
  ),
];
