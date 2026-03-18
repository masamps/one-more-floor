import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:one_more_floor/game/components/safe_zone_component.dart';
import 'package:one_more_floor/game/hit_quality.dart';
import 'package:one_more_floor/game/systems/difficulty_system.dart';
import 'package:one_more_floor/game/systems/reward_system.dart';
import 'package:one_more_floor/services/cosmetic_catalog.dart';

void main() {
  group('RewardSystem', () {
    test('keeps early cash outs valid without exploding too fast', () {
      final rewardSystem = RewardSystem();

      expect(rewardSystem.rewardForFloor(1), 12);
      expect(rewardSystem.rewardForFloor(2), 22);
      expect(rewardSystem.rewardForFloor(3), 35);
      expect(rewardSystem.rewardForFloor(4), 52);
      expect(rewardSystem.rewardForFloor(5), 73);
    });

    test('always increases reward as floors rise', () {
      final rewardSystem = RewardSystem();

      var previous = rewardSystem.rewardForFloor(1);
      for (var floor = 2; floor <= 50; floor++) {
        final current = rewardSystem.rewardForFloor(floor);
        expect(current, greaterThan(previous));
        previous = current;
      }
    });

    test('applies hit quality bonuses', () {
      final rewardSystem = RewardSystem();

      expect(
        rewardSystem.rewardForHit(floor: 4, quality: HitQuality.perfect),
        65,
      );
      expect(
        rewardSystem.rewardForHit(floor: 4, quality: HitQuality.great),
        57,
      );
      expect(rewardSystem.rewardForHit(floor: 4, quality: HitQuality.safe), 52);
    });
  });

  group('DifficultySystem', () {
    test('uses a friendlier early game and a mastery-focused late game', () {
      final difficultySystem = DifficultySystem();

      final floorOne = difficultySystem.profileForFloor(1);
      final floorTen = difficultySystem.profileForFloor(10);
      final floorThirty = difficultySystem.profileForFloor(30);

      expect(floorOne.safeZoneWidthFactor, closeTo(0.38, 0.0001));
      expect(floorOne.perfectZoneWidthFactor, closeTo(0.12, 0.0001));
      expect(floorOne.markerSpeed, closeTo(1.0, 0.0001));
      expect(floorTen.safeZoneWidthFactor, closeTo(0.27, 0.0001));
      expect(floorTen.perfectZoneWidthFactor, closeTo(0.0735, 0.0001));
      expect(floorThirty.safeZoneWidthFactor, closeTo(0.14, 0.0001));
      expect(floorThirty.perfectZoneWidthFactor, closeTo(0.03, 0.0001));
      expect(floorThirty.markerSpeed, closeTo(2.92, 0.0001));
    });

    test('never shrinks the safe zone below the floor clamp', () {
      final difficultySystem = DifficultySystem();

      final profile = difficultySystem.profileForFloor(999);

      expect(profile.safeZoneWidthFactor, 0.14);
      expect(profile.perfectZoneWidthFactor, 0.03);
      expect(profile.markerSpeed, 2.95);
      expect(profile.visualIntensity, inInclusiveRange(0.12, 0.72));
    });
  });

  group('SafeZoneComponent', () {
    test('evaluates perfect, great, safe, and fail hits', () {
      final component = SafeZoneComponent()
        ..configure(
          barRect: const ui.Rect.fromLTWH(0, 0, 100, 20),
          barVisual: CosmeticCatalog.timingBarSkinById(
            CosmeticCatalog.defaultTimingBarSkinId,
          ),
          startRatio: 0.3,
          safeWidthRatio: 0.3,
          greatWidthRatio: 0.18,
          perfectWidthRatio: 0.08,
          visualIntensity: 0.2,
          particleEffect: CosmeticCatalog.particleEffectById(
            CosmeticCatalog.defaultParticleEffectId,
          ),
        );

      expect(component.evaluateHitQuality(0.45), HitQuality.perfect);
      expect(component.evaluateHitQuality(0.39), HitQuality.great);
      expect(component.evaluateHitQuality(0.31), HitQuality.safe);
      expect(component.evaluateHitQuality(0.12), HitQuality.fail);
    });
  });
}
