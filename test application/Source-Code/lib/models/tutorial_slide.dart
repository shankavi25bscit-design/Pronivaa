import 'package:flutter/material.dart';

/// Shows a simple noun-to-pronoun replacement visual (e.g., "Maya" -> "she").
class PronounSwapPair {
  const PronounSwapPair({
    required this.before,
    required this.after,
    this.caption = '',
  });

  final String before;
  final String after;
  final String caption;
}

/// Side-by-side comparison showing how pronouns make sentences smoother.
class TutorialComparison {
  const TutorialComparison({
    required this.beforeSentence,
    required this.afterSentence,
    required this.takeaway,
  });

  final String beforeSentence;
  final String afterSentence;
  final String takeaway;
}

/// An easy, everyday example displayed inside a colorful tutorial slide.
class TutorialExample {
  const TutorialExample({
    required this.label,
    required this.sentence,
    required this.focusWord,
  });

  final String label;
  final String sentence;
  final String focusWord;
}

/// One swipeable visual lesson slide in the Beginner's Pronoun Tutorial.
class TutorialSlide {
  const TutorialSlide({
    required this.id,
    required this.stepLabel,
    required this.title,
    required this.subtitle,
    required this.explanation,
    required this.accentColor,
    required this.icon,
    required this.quickTip,
    this.swaps = const [],
    this.comparison,
    this.examples = const [],
  });

  final String id;
  final String stepLabel;
  final String title;
  final String subtitle;
  final String explanation;
  final Color accentColor;
  final IconData icon;
  final String quickTip;
  final List<PronounSwapPair> swaps;
  final TutorialComparison? comparison;
  final List<TutorialExample> examples;
}

/// A gentle beginner multiple-choice check at the end of the tutorial.
class TutorialWarmupQuestion {
  const TutorialWarmupQuestion({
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
