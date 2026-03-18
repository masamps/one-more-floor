enum DailyMissionMetric { reachFloor, cashOuts, perfectHits, coinsEarned }

class DailyMissionDefinition {
  const DailyMissionDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.metric,
    required this.target,
    required this.rewardCoins,
  });

  final String id;
  final String title;
  final String description;
  final DailyMissionMetric metric;
  final int target;
  final int rewardCoins;
}

class DailyMissionStatus {
  const DailyMissionStatus({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
    required this.rewardCoins,
    required this.rewarded,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final int progress;
  final int rewardCoins;
  final bool rewarded;

  bool get isCompleted => progress >= target;
  double get completion =>
      target == 0 ? 0 : (progress / target).clamp(0.0, 1.0);
}

class LoginStreakStatus {
  const LoginStreakStatus({
    required this.currentStreak,
    required this.lastRewardCoins,
    required this.rewardClaimedToday,
    required this.nextRewardCoins,
  });

  final int currentStreak;
  final int lastRewardCoins;
  final bool rewardClaimedToday;
  final int nextRewardCoins;
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final int target;
}

class AchievementStatus {
  const AchievementStatus({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.target,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final int progress;
  final int target;
  final bool unlocked;

  double get completion =>
      target == 0 ? 0 : (progress / target).clamp(0.0, 1.0);
}

class RetentionSnapshot {
  const RetentionSnapshot({
    required this.dailyMissions,
    required this.streak,
    required this.achievements,
    this.justGrantedStreakReward,
  });

  final List<DailyMissionStatus> dailyMissions;
  final LoginStreakStatus streak;
  final List<AchievementStatus> achievements;
  final int? justGrantedStreakReward;
}
