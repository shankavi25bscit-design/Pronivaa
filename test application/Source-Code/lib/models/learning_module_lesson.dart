/// A real-life scenario showing how a pronoun is used naturally.
class RealLifeExample {
  const RealLifeExample({
    required this.contextLabel,
    required this.sentence,
    required this.highlightedPronoun,
    required this.explanation,
  });

  final String contextLabel;
  final String sentence;
  final String highlightedPronoun;
  final String explanation;
}

/// A structured unit inside the Pronoun Learning Module.
class LearningModuleUnit {
  const LearningModuleUnit({
    required this.id,
    required this.topicId,
    required this.title,
    required this.definition,
    required this.simpleExplanation,
    required this.keyPronouns,
    required this.examples,
  });

  final String id;
  final String topicId;
  final String title;
  final String definition;
  final String simpleExplanation;
  final List<String> keyPronouns;
  final List<RealLifeExample> examples;
}
