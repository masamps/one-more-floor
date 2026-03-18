import 'package:flutter_test/flutter_test.dart';
import 'package:one_more_floor/game/hit_quality.dart';
import 'package:one_more_floor/services/retention_service.dart';
import 'package:one_more_floor/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('RetentionService', () {
    test(
      'grants increasing streak rewards and resets after a missed day',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final saveService = SaveService();
        await saveService.init();
        final retentionService = RetentionService(saveService: saveService);

        final dayOne = await retentionService.checkIn(
          now: DateTime(2026, 3, 17),
        );
        final dayTwo = await retentionService.checkIn(
          now: DateTime(2026, 3, 18),
        );
        final resetDay = await retentionService.checkIn(
          now: DateTime(2026, 3, 20),
        );

        expect(dayOne.justGrantedStreakReward, 25);
        expect(dayTwo.justGrantedStreakReward, 40);
        expect(resetDay.streak.currentStreak, 1);
        expect(saveService.loadProgress().totalCoins, 90);
      },
    );

    test('tracks missions and achievements from gameplay events', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final saveService = SaveService();
      await saveService.init();
      final retentionService = RetentionService(saveService: saveService);
      final date = DateTime(2026, 3, 17);

      await retentionService.recordHitQuality(HitQuality.perfect, now: date);
      final snapshot = await retentionService.recordRunOutcome(
        floorsReached: 10,
        cashedOut: true,
        coinsEarned: 600,
        now: date,
      );

      expect(
        snapshot.dailyMissions
            .firstWhere((mission) => mission.id == 'reach_floor_5')
            .rewarded,
        isTrue,
      );
      expect(
        snapshot.dailyMissions
            .firstWhere((mission) => mission.id == 'earn_500')
            .rewarded,
        isTrue,
      );
      expect(
        snapshot.achievements
            .firstWhere((achievement) => achievement.id == 'first_perfect')
            .unlocked,
        isTrue,
      );
      expect(
        snapshot.achievements
            .firstWhere((achievement) => achievement.id == 'reach_floor_10')
            .unlocked,
        isTrue,
      );
      expect(saveService.loadProgress().totalCoins, 300);
    });
  });
}
