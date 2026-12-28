/// An unlockable milestone reward in Proniva's gamification system.
class GamificationReward {
  const GamificationReward({
    required this.id,
    required this.title,
    required this.description,
    required this.requirementLabel,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final String requirementLabel;
  final bool isUnlocked;
}

/// Computes total gamification points and unlockable rewards from learner stats.
class GamificationCalculator {
  const GamificationCalculator._();

  static int totalPoints({
    required int gameXp,
    required int attemptCount,
    required int conversationCount,
    required int unlockedBadges,
  }) {
    return gameXp +
        (attemptCount * 25) +
        (conversationCount * 30) +
        (unlockedBadges * 50);
  }

  static List<GamificationReward> buildRewards({
    required int points,
    required int streakDays,
    required int masteredTopics,
    required int unlockedBadges,
  }) {
    return [
      GamificationReward(
        id: 'rew-starter',
        title: 'First Steps Ribbon',
        description: 'Earned for starting your pronoun learning journey.',
        requirementLabel: '50+ pts',
        isUnlocked: points >= 50,
      ),
      GamificationReward(
        id: 'rew-streak',
        title: '3-Day Streak Flame',
        description: 'Awarded for practicing three days in a row.',
        requirementLabel: '3d streak',
        isUnlocked: streakDays >= 3,
      ),
      GamificationReward(
        id: 'rew-collector',
        title: 'Badge Collector Crest',
        description: 'Unlocked by earning at least 3 achievement badges.',
        requirementLabel: '3+ badges',
        isUnlocked: unlockedBadges >= 3,
      ),
      GamificationReward(
        id: 'rew-master',
        title: 'Pronoun Mastery Trophy',
        description: 'Awarded for mastering 4 or more pronoun types.',
        requirementLabel: '4+ mastered',
        isUnlocked: masteredTopics >= 4,
      ),
    ];
  }
}
