import 'game_balance.dart';

class DifficultyProfile {
  const DifficultyProfile({
    required this.safeZoneWidthFactor,
    required this.perfectZoneWidthFactor,
    required this.greatZoneWidthFactor,
    required this.markerSpeed,
    required this.visualIntensity,
  });

  final double safeZoneWidthFactor;
  final double perfectZoneWidthFactor;
  final double greatZoneWidthFactor;
  final double markerSpeed;
  final double visualIntensity;
}

class DifficultySystem {
  // The curve is split into three bands:
  // - early floors stay generous so the player learns the loop quickly
  // - mid floors tighten fast enough to create "one more floor" tension
  // - late floors lean on mastery, but clamps keep the game readable
  DifficultyProfile profileForFloor(int floor) {
    final tunedFloor = floor.clamp(1, 9999);

    final safeZoneWidthFactor = _safeZoneWidthForFloor(tunedFloor);
    final perfectZoneWidthFactor = _perfectZoneWidthForFloor(tunedFloor);
    final markerSpeed = _markerSpeedForFloor(tunedFloor);
    final greatZoneWidthFactor =
        (perfectZoneWidthFactor * GameBalance.greatZoneMultiplier).clamp(
          perfectZoneWidthFactor,
          safeZoneWidthFactor * GameBalance.maxGreatZoneShare,
        );
    final visualIntensity =
        (GameBalance.visualIntensityStart +
                tunedFloor * GameBalance.visualIntensityStep)
            .clamp(
              GameBalance.visualIntensityStart,
              GameBalance.maxVisualIntensity,
            );

    return DifficultyProfile(
      safeZoneWidthFactor: safeZoneWidthFactor,
      perfectZoneWidthFactor: perfectZoneWidthFactor,
      greatZoneWidthFactor: greatZoneWidthFactor,
      markerSpeed: markerSpeed,
      visualIntensity: visualIntensity,
    );
  }

  double _safeZoneWidthForFloor(int floor) {
    if (floor <= GameBalance.earlyFloorsEnd) {
      return GameBalance.earlySafeZoneStart -
          (floor - 1) * GameBalance.earlySafeZoneStep;
    }

    if (floor <= GameBalance.midFloorsEnd) {
      return GameBalance.midSafeZoneStart -
          (floor - GameBalance.earlyFloorsEnd) * GameBalance.midSafeZoneStep;
    }

    return (GameBalance.lateSafeZoneStart -
            (floor - GameBalance.midFloorsEnd) * GameBalance.lateSafeZoneStep)
        .clamp(GameBalance.minSafeZoneWidth, GameBalance.lateSafeZoneStart);
  }

  double _perfectZoneWidthForFloor(int floor) {
    if (floor <= GameBalance.earlyFloorsEnd) {
      return GameBalance.earlyPerfectZoneStart -
          (floor - 1) * GameBalance.earlyPerfectZoneStep;
    }

    if (floor <= GameBalance.midFloorsEnd) {
      return GameBalance.midPerfectZoneStart -
          (floor - GameBalance.earlyFloorsEnd) * GameBalance.midPerfectZoneStep;
    }

    return (GameBalance.latePerfectZoneStart -
            (floor - GameBalance.midFloorsEnd) *
                GameBalance.latePerfectZoneStep)
        .clamp(
          GameBalance.minPerfectZoneWidth,
          GameBalance.latePerfectZoneStart,
        );
  }

  double _markerSpeedForFloor(int floor) {
    if (floor <= GameBalance.earlyFloorsEnd) {
      return GameBalance.earlyMarkerSpeedStart +
          (floor - 1) * GameBalance.earlyMarkerSpeedStep;
    }

    if (floor <= GameBalance.midFloorsEnd) {
      return GameBalance.midMarkerSpeedStart +
          (floor - GameBalance.earlyFloorsEnd) * GameBalance.midMarkerSpeedStep;
    }

    return (GameBalance.lateMarkerSpeedStart +
            (floor - GameBalance.midFloorsEnd) *
                GameBalance.lateMarkerSpeedStep)
        .clamp(GameBalance.lateMarkerSpeedStart, GameBalance.maxMarkerSpeed);
  }
}
