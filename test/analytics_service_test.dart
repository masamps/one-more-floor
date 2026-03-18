import 'package:flutter_test/flutter_test.dart';
import 'package:one_more_floor/game/hit_quality.dart';
import 'package:one_more_floor/game/one_more_floor_game.dart';
import 'package:one_more_floor/services/analytics_service.dart';

void main() {
  group('AnalyticsService', () {
    test('buffers recent events and trims old ones', () {
      final service = AnalyticsService(maxBufferedEvents: 2);

      service.trackEvent(
        name: 'one',
        category: AnalyticsEventCategory.gameplay,
      );
      service.trackEvent(
        name: 'two',
        category: AnalyticsEventCategory.gameplay,
      );
      service.trackEvent(
        name: 'three',
        category: AnalyticsEventCategory.gameplay,
      );

      expect(service.recentEvents.value.map((event) => event.name), <String>[
        'two',
        'three',
      ]);
    });

    test('captures gameplay inspection fields in floor events', () {
      final service = AnalyticsService();

      service.trackFloorConfigured(
        snapshot: const GameplayDebugSnapshot(
          currentFloor: 4,
          markerSpeed: 1.75,
          safeZoneWidth: 0.28,
          perfectZoneWidth: 0.07,
          runCoins: 52,
          lastHitQuality: HitQuality.great,
        ),
      );

      final event = service.recentEvents.value.single;
      expect(event.name, 'floor_configured');
      expect(event.parameters['floor'], 4);
      expect(event.parameters['marker_speed'], '1.75');
      expect(event.parameters['safe_zone_width'], '0.280');
      expect(event.parameters['perfect_zone_width'], '0.070');
      expect(event.parameters['run_coins'], 52);
    });
  });
}
