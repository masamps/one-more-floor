class GameBalance {
  const GameBalance._();

  // Central balancing knobs live here so tuning passes only touch one file.
  // Early band: onboarding and first successes should feel generous.
  static const int earlyFloorsEnd = 5;
  static const double earlySafeZoneStart = 0.38;
  static const double earlySafeZoneStep = 0.015;
  static const double earlyPerfectZoneStart = 0.12;
  static const double earlyPerfectZoneStep = 0.006;
  static const double earlyMarkerSpeedStart = 1.0;
  static const double earlyMarkerSpeedStep = 0.08;

  // Mid band: tighten the loop enough to create temptation and tension.
  static const int midFloorsEnd = 15;
  static const double midSafeZoneStart = 0.32;
  static const double midSafeZoneStep = 0.01;
  static const double midPerfectZoneStart = 0.096;
  static const double midPerfectZoneStep = 0.0045;
  static const double midMarkerSpeedStart = 1.32;
  static const double midMarkerSpeedStep = 0.085;

  // Late band: reward mastery, but keep values readable with clamps.
  static const double lateSafeZoneStart = 0.22;
  static const double lateSafeZoneStep = 0.006;
  static const double minSafeZoneWidth = 0.14;
  static const double latePerfectZoneStart = 0.051;
  static const double latePerfectZoneStep = 0.0018;
  static const double minPerfectZoneWidth = 0.03;
  static const double lateMarkerSpeedStart = 2.17;
  static const double lateMarkerSpeedStep = 0.05;
  static const double maxMarkerSpeed = 2.95;

  static const double greatZoneMultiplier = 2.25;
  static const double maxGreatZoneShare = 0.72;
  static const double visualIntensityStart = 0.12;
  static const double visualIntensityStep = 0.022;
  static const double maxVisualIntensity = 0.72;

  // Reward curve: enough growth to tempt the next floor, but flatter than a
  // pure exponential so short sessions do not over-inflate the economy.
  static const double rewardBase = 7;
  static const double rewardLinearPerFloor = 3;
  static const double rewardPower = 1.92;
  static const double rewardPowerScale = 2.3;
}
