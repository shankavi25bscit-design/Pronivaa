/// Context category used to filter everyday pronoun conversations.
enum ConversationCategory {
  dailyLife('Daily Life'),
  workAndStudy('Work & Study'),
  social('Social'),
  travel('Travel');

  const ConversationCategory(this.label);

  final String label;
}

/// One spoken turn inside an everyday dialogue.
class DialogueLine {
  const DialogueLine({
    required this.speaker,
    required this.text,
    this.highlightedPronouns = const [],
    this.isRightAligned = false,
    this.pronounNote = '',
  });

  final String speaker;
  final String text;
  final List<String> highlightedPronouns;
  final bool isRightAligned;
  final String pronounNote;
}

/// Interactive "Your Turn" reply check at the end of a conversation.
class ConversationReplyChallenge {
  const ConversationReplyChallenge({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// A real-world conversation lesson showing natural pronoun use in context.
class ConversationLesson {
  const ConversationLesson({
    required this.id,
    required this.title,
    required this.setting,
    required this.category,
    required this.summary,
    required this.pronounTypes,
    required this.lines,
    required this.replyChallenge,
    required this.naturalTip,
  });

  final String id;
  final String title;
  final String setting;
  final ConversationCategory category;
  final String summary;
  final List<String> pronounTypes;
  final List<DialogueLine> lines;
  final ConversationReplyChallenge replyChallenge;
  final String naturalTip;
}
