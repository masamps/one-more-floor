import 'package:flutter/foundation.dart';

import '../game/hit_quality.dart';
import '../game/one_more_floor_game.dart';

enum AnalyticsEventCategory {
  gameplay,
  economy,
  monetization,
  navigation,
  retention,
}

class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    required this.category,
    required this.timestamp,
    required this.parameters,
  });

  final String name;
  final AnalyticsEventCategory category;
  final DateTime timestamp;
  final Map<String, Object?> parameters;

  String get debugSummary {
    final details = parameters.entries
        .map((entry) => '${entry.key}=${entry.value}')
        .join(', ');
    return details.isEmpty ? name : '$name [$details]';
  }
}

class AnalyticsService {
  AnalyticsService({this.maxBufferedEvents = 100, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final int maxBufferedEvents;
  final DateTime Function() _clock;

  final ValueNotifier<List<AnalyticsEvent>> recentEvents =
      ValueNotifier<List<AnalyticsEvent>>(<AnalyticsEvent>[]);

  void trackEvent({
    required String name,
    required AnalyticsEventCategory category,
    Map<String, Object?> parameters = const <String, Object?>{},
  }) {
    final event = AnalyticsEvent(
      name: name,
      category: category,
      timestamp: _clock(),
      parameters: parameters,
    );

    final nextEvents = List<AnalyticsEvent>.from(recentEvents.value)
      ..add(event);
    if (nextEvents.length > maxBufferedEvents) {
      nextEvents.removeRange(0, nextEvents.length - maxBufferedEvents);
    }
    recentEvents.value = List<AnalyticsEvent>.unmodifiable(nextEvents);

    if (kDebugMode) {
      debugPrint('[analytics] ${event.debugSummary}');
    }
  }

  void trackRunStarted({required int floor}) {
    trackEvent(
      name: 'run_started',
      category: AnalyticsEventCategory.gameplay,
      parameters: <String, Object?>{'floor': floor},
    );
  }

  void trackFloorConfigured({required GameplayDebugSnapshot snapshot}) {
    trackEvent(
      name: 'floor_configured',
      category: AnalyticsEventCategory.gameplay,
      parameters: <String, Object?>{
        'floor': snapshot.currentFloor,
        'marker_speed': snapshot.markerSpeed.toStringAsFixed(2),
        'safe_zone_width': snapshot.safeZoneWidth.toStringAsFixed(3),
        'perfect_zone_width': snapshot.perfectZoneWidth.toStringAsFixed(3),
        'run_coins': snapshot.runCoins,
      },
    );
  }

  void trackHitResolved({
    required int floor,
    required HitQuality quality,
    required int runCoins,
  }) {
    trackEvent(
      name: 'hit_resolved',
      category: AnalyticsEventCategory.gameplay,
      parameters: <String, Object?>{
        'floor': floor,
        'quality': quality.name,
        'run_coins': runCoins,
      },
    );
  }

  void trackCashOutRequested({required int floor, required int runCoins}) {
    trackEvent(
      name: 'cash_out_requested',
      category: AnalyticsEventCategory.economy,
      parameters: <String, Object?>{'floor': floor, 'run_coins': runCoins},
    );
  }

  void trackRunResolved({required RunResolution resolution}) {
    trackEvent(
      name: 'run_resolved',
      category: AnalyticsEventCategory.gameplay,
      parameters: <String, Object?>{
        'result': resolution.type.name,
        'floors_reached': resolution.floorsReached,
        'coins_earned': resolution.coinsEarned,
        'can_continue': resolution.canContinue,
      },
    );
  }

  void trackContinueUsed({required int floor}) {
    trackEvent(
      name: 'continue_used',
      category: AnalyticsEventCategory.monetization,
      parameters: <String, Object?>{'floor': floor},
    );
  }
}
