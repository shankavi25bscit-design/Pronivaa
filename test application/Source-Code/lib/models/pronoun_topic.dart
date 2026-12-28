/// High-level grouping used for filtering pronoun lessons.
enum PronounCategory {
  core('Core'),
  pointingAndLinking('Pointing & Linking'),
  special('Special');

  const PronounCategory(this.label);

  final String label;
}

/// An everyday sentence demonstrating a pronoun in context.
class UsageExample {
  const UsageExample({
    required this.situation,
    required this.sentence,
    required this.highlightedPronoun,
    required this.tip,
  });

  final String situation;
  final String sentence;
  final String highlightedPronoun;
  final String tip;
}

/// A multiple-choice practice question tied to a pronoun topic.
class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String topicId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// A complete pronoun lesson with plain-language rules, examples, and quiz items.
class PronounTopic {
  const PronounTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.explanation,
    required this.commonPronouns,
    required this.keyRules,
    required this.commonMistake,
    required this.guidedPrompt,
    required this.examples,
    required this.questions,
  });

  final String id;
  final String title;
  final String subtitle;
  final PronounCategory category;
  final String explanation;
  final List<String> commonPronouns;
  final List<String> keyRules;
  final String commonMistake;
  final String guidedPrompt;
  final List<UsageExample> examples;
  final List<PracticeQuestion> questions;
}
