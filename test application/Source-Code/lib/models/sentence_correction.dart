/// One interactive sentence containing a single pronoun mistake to spot and fix.
class SentenceCorrectionItem {
  const SentenceCorrectionItem({
    required this.id,
    required this.topicId,
    required this.pronounType,
    required this.context,
    required this.tokens,
    required this.mistakeIndex,
    required this.options,
    required this.correctOptionIndex,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final String topicId;
  final String pronounType;
  final String context;

  /// Sentence split into clean tappable word tokens.
  final List<String> tokens;

  /// Index inside [tokens] containing the pronoun mistake.
  final int mistakeIndex;

  /// Replacement options shown once the learner finds the mistake.
  final List<String> options;
  final int correctOptionIndex;

  /// Short rule hint revealed on demand before finding the mistake.
  final String hint;

  /// Plain-language explanation shown after fixing the sentence.
  final String explanation;

  String get mistakeWord => tokens[mistakeIndex];

  String get correctReplacement => options[correctOptionIndex];

  String get originalSentence => tokens.join(' ');

  /// Builds the corrected sentence preserving trailing punctuation if present.
  String get correctedSentence {
    final fixedTokens = [...tokens];
    final original = fixedTokens[mistakeIndex];
    final trailingPunct = RegExp(r'[.,!?]+$').stringMatch(original) ?? '';
    final replacement = correctReplacement;
    fixedTokens[mistakeIndex] =
        trailingPunct.isNotEmpty && !replacement.endsWith(trailingPunct)
            ? '$replacement$trailingPunct'
            : replacement;
    return fixedTokens.join(' ');
  }
}
