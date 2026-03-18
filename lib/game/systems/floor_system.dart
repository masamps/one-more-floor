import 'difficulty_system.dart';
import 'reward_system.dart';

class FloorState {
  const FloorState({
    required this.floor,
    required this.reward,
    required this.projectedTotal,
    required this.difficulty,
  });

  final int floor;
  final int reward;
  final int projectedTotal;
  final DifficultyProfile difficulty;
}

class FloorSystem {
  const FloorSystem({
    required this.difficultySystem,
    required this.rewardSystem,
  });

  final DifficultySystem difficultySystem;
  final RewardSystem rewardSystem;

  FloorState buildFloor({required int floor, required int currentRunCoins}) {
    final reward = rewardSystem.rewardForFloor(floor);
    return FloorState(
      floor: floor,
      reward: reward,
      projectedTotal: currentRunCoins + reward,
      difficulty: difficultySystem.profileForFloor(floor),
    );
  }
}
