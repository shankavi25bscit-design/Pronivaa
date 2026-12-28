import 'package:flutter/material.dart';

/// Tracks milestone badges earned across lessons, quizzes, daily practice,
/// conversations, and Pronoun Arcade games.
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.currentValue,
    required this.targetValue,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final int currentValue;
  final int targetValue;
  final bool isUnlocked;

  double get progress {
    if (isUnlocked) return 1.0;
    if (targetValue <= 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }
}
