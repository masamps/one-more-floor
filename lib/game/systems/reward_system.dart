import 'dart:math';

import '../hit_quality.dart';
import 'game_balance.dart';

class RewardSystem {
  // Rewards blend a linear term with a softened power curve:
  // - early floors still cash out for something meaningful
  // - each new floor remains tempting enough to push the run further
  // - the exponent stays below the old curve so the economy grows slower
  //   and doesn't flood the meta too quickly during short sessions
  int rewardForFloor(int floor) {
    if (floor <= 0) {
      return 0;
    }

    return (GameBalance.rewardBase +
            floor * GameBalance.rewardLinearPerFloor +
            pow(floor, GameBalance.rewardPower) * GameBalance.rewardPowerScale)
        .round();
  }

  int projectedTotal(int currentTotal, int nextFloor) {
    return currentTotal + rewardForFloor(nextFloor);
  }

  int rewardForHit({required int floor, required HitQuality quality}) {
    final baseReward = rewardForFloor(floor);
    return (baseReward * quality.rewardMultiplier).round();
  }
}
