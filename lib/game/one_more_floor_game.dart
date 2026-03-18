import 'dart:math';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../services/cosmetic_catalog.dart';
import 'components/marker_component.dart';
import 'components/safe_zone_component.dart';
import 'components/tower_component.dart';
import 'hit_quality.dart';
import 'systems/difficulty_system.dart';
import 'systems/floor_system.dart';
import 'systems/game_balance.dart';
import 'systems/reward_system.dart';

enum RunPhase { ready, active, awaitingChoice, failed, resolved }

enum RunResolutionType { failed, cashedOut }

class RunSnapshot {
  const RunSnapshot({
    required this.currentFloor,
    required this.highestFloorReached,
    required this.runCoins,
    required this.nextReward,
    required this.phase,
    required this.canContinue,
    this.lastHitQuality,
  });

  final int currentFloor;
  final int highestFloorReached;
  final int runCoins;
  final int nextReward;
  final RunPhase phase;
  final bool canContinue;
  final HitQuality? lastHitQuality;
}

class RunResolution {
  const RunResolution({
    required this.type,
    required this.floorsReached,
    required this.coinsEarned,
    required this.canContinue,
  });

  final RunResolutionType type;
  final int floorsReached;
  final int coinsEarned;
  final bool canContinue;

  bool get didFail => type == RunResolutionType.failed;
}

class GameplayDebugSnapshot {
  const GameplayDebugSnapshot({
    required this.currentFloor,
    required this.markerSpeed,
    required this.safeZoneWidth,
    required this.perfectZoneWidth,
    required this.runCoins,
    this.lastHitQuality,
  });

  final int currentFloor;
  final double markerSpeed;
  final double safeZoneWidth;
  final double perfectZoneWidth;
  final int runCoins;
  final HitQuality? lastHitQuality;
}

class OneMoreFloorGame extends FlameGame {
  OneMoreFloorGame({CosmeticLoadout? cosmeticLoadout})
    : _cosmeticLoadout =
          cosmeticLoadout ??
          const CosmeticLoadout(
            towerSkin: TowerSkinVisual(
              baseColors: <Color>[Color(0xFFD8E5FF), Color(0xFFFFFFFF)],
              shadowGlow: Color(0x66FFFFFF),
            ),
            timingBarSkin: TimingBarVisual(
              style: TimingBarStyle.solidMinimal,
              baseColors: <Color>[Color(0x40FFFFFF), Color(0x26FFFFFF)],
              safeZoneColors: <Color>[Color(0xFF9FE3C8), Color(0xFFB4BFFF)],
              greatColor: Color(0x99EAFBFF),
              perfectColor: Color(0xDDFFFFFF),
              borderColor: Color(0x44FFFFFF),
              sheenColor: Color(0x8CFFFFFF),
            ),
            markerSkin: MarkerVisual(
              shape: MarkerShape.circle,
              primaryColor: Color(0xFFFFFFFF),
              secondaryColor: Color(0xFFDDE8FF),
              strokeColor: Color(0xFFF8FBFF),
            ),
            backgroundTheme: BackgroundThemeVisual(
              homeGradient: <Color>[
                Color(0xFFF5F8FF),
                Color(0xFFE7EFFB),
                Color(0xFFDCE7F8),
              ],
              gameGradient: <Color>[
                Color(0xFF0F1A2C),
                Color(0xFF1B3356),
                Color(0xFF2D537B),
              ],
            ),
            particleEffect: ParticleEffectVisual(
              perfectGlow: Color(0xFFFFF3B0),
              greatGlow: Color(0xFFB7FFF0),
              safeGlow: Color(0xFFDFF7FF),
              failGlow: Color(0xFFFF6A6A),
              intensity: 1,
            ),
          ),
      super();

  final CosmeticLoadout _cosmeticLoadout;

  final difficultySystem = DifficultySystem();
  final rewardSystem = RewardSystem();
  late final FloorSystem floorSystem = FloorSystem(
    difficultySystem: difficultySystem,
    rewardSystem: rewardSystem,
  );

  final towerComponent = TowerComponent();
  final safeZoneComponent = SafeZoneComponent();
  final markerComponent = MarkerComponent();
  final runState = ValueNotifier<RunSnapshot>(
    const RunSnapshot(
      currentFloor: 1,
      highestFloorReached: 0,
      runCoins: 0,
      nextReward: 10,
      phase: RunPhase.ready,
      canContinue: true,
      lastHitQuality: null,
    ),
  );
  final debugState = ValueNotifier<GameplayDebugSnapshot>(
    const GameplayDebugSnapshot(
      currentFloor: 1,
      markerSpeed: GameBalance.earlyMarkerSpeedStart,
      safeZoneWidth: GameBalance.earlySafeZoneStart,
      perfectZoneWidth: GameBalance.earlyPerfectZoneStart,
      runCoins: 0,
      lastHitQuality: null,
    ),
  );

  final _random = Random();

  Rect _towerBounds = Rect.zero;
  Rect _barRect = Rect.zero;
  DifficultyProfile _currentDifficultyProfile = const DifficultyProfile(
    safeZoneWidthFactor: GameBalance.earlySafeZoneStart,
    perfectZoneWidthFactor: GameBalance.earlyPerfectZoneStart,
    greatZoneWidthFactor: 0.27,
    markerSpeed: GameBalance.earlyMarkerSpeedStart,
    visualIntensity: GameBalance.visualIntensityStart,
  );
  int _currentFloor = 1;
  int _highestFloorReached = 0;
  int _runCoins = 0;
  bool _continueUsed = false;
  bool _resolutionLocked = false;
  double _pendingFloorAdvanceDelay = 0;
  RunResolution? _pendingResolution;
  double _pendingResolutionDelay = 0;

  void Function(HitQuality quality)? onHitResolved;
  void Function(RunResolution resolution)? onRunResolved;

  @override
  Future<void> onLoad() async {
    await add(towerComponent);
    await add(safeZoneComponent);
    await add(markerComponent);
    _layout(size.toSize());
    startNewRun();
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_pendingFloorAdvanceDelay > 0) {
      _pendingFloorAdvanceDelay = max(0, _pendingFloorAdvanceDelay - dt);
      if (_pendingFloorAdvanceDelay == 0 &&
          runState.value.phase == RunPhase.awaitingChoice) {
        continueClimb();
      }
    }

    if (_pendingResolution == null) {
      return;
    }

    _pendingResolutionDelay = max(0, _pendingResolutionDelay - dt);
    if (_pendingResolutionDelay > 0) {
      return;
    }

    final resolution = _pendingResolution;
    _pendingResolution = null;
    if (resolution != null) {
      _emitResolution(resolution);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout(size.toSize());
    _configureCurrentFloor(emitSnapshot: false, emitDebugSnapshot: false);
  }

  // The core loop is deliberately small: prepare floor, move marker, resolve tap,
  // then keep the climb moving while still allowing the player to cash out anytime.
  void startNewRun() {
    _currentFloor = 1;
    _highestFloorReached = 0;
    _runCoins = 0;
    _continueUsed = false;
    _resolutionLocked = false;
    _pendingFloorAdvanceDelay = 0;
    _pendingResolution = null;
    _pendingResolutionDelay = 0;
    _configureCurrentFloor();
  }

  void stopMarker() {
    if (runState.value.phase != RunPhase.active) {
      return;
    }

    markerComponent.stop();
    final hitQuality = safeZoneComponent.evaluateHitQuality(
      markerComponent.progress,
    );
    onHitResolved?.call(hitQuality);

    if (hitQuality.isSuccess) {
      _runCoins += rewardSystem.rewardForHit(
        floor: _currentFloor,
        quality: hitQuality,
      );
      _highestFloorReached = max(_highestFloorReached, _currentFloor);
      markerComponent.triggerHitFeedback(hitQuality);
      safeZoneComponent.triggerHitFeedback(hitQuality);
      towerComponent.triggerSuccessPulse(switch (hitQuality) {
        HitQuality.perfect => 1.2,
        HitQuality.great => 0.8,
        HitQuality.safe => 0.45,
        HitQuality.fail => 0,
      });
      _setSnapshot(
        phase: RunPhase.awaitingChoice,
        nextReward: rewardSystem.rewardForFloor(_currentFloor + 1),
        lastHitQuality: hitQuality,
      );
      // Keep just enough pause for hit feedback to land without making the
      // board feel like it reset between floors.
      _pendingFloorAdvanceDelay = 0.24;
      return;
    }

    markerComponent.triggerFailure();
    safeZoneComponent.triggerHitFeedback(HitQuality.fail);
    towerComponent.triggerFailureShake();
    _setSnapshot(phase: RunPhase.failed, lastHitQuality: HitQuality.fail);
    _queueResolution(
      RunResolution(
        type: RunResolutionType.failed,
        floorsReached: _highestFloorReached,
        coinsEarned: 0,
        canContinue: !_continueUsed,
      ),
      delay: 0.22,
    );
  }

  void continueClimb() {
    if (runState.value.phase != RunPhase.awaitingChoice) {
      return;
    }

    _pendingFloorAdvanceDelay = 0;
    _currentFloor += 1;
    _configureCurrentFloor(smoothTransition: true);
  }

  void cashOut() {
    if (_runCoins <= 0) {
      return;
    }

    if (runState.value.phase != RunPhase.active &&
        runState.value.phase != RunPhase.awaitingChoice) {
      return;
    }

    _pendingFloorAdvanceDelay = 0;
    _setSnapshot(phase: RunPhase.resolved);
    _queueResolution(
      RunResolution(
        type: RunResolutionType.cashedOut,
        floorsReached: _highestFloorReached,
        coinsEarned: _runCoins,
        canContinue: false,
      ),
      delay: 0.12,
    );
  }

  void continueAfterFailure() {
    if (runState.value.phase != RunPhase.failed || _continueUsed) {
      return;
    }

    _continueUsed = true;
    _resolutionLocked = false;
    _pendingFloorAdvanceDelay = 0;
    _pendingResolution = null;
    _pendingResolutionDelay = 0;
    _configureCurrentFloor();
  }

  void _queueResolution(RunResolution resolution, {required double delay}) {
    _pendingResolution = resolution;
    _pendingResolutionDelay = delay;
  }

  void _emitResolution(RunResolution resolution) {
    if (_resolutionLocked) {
      return;
    }

    _resolutionLocked = true;
    onRunResolved?.call(resolution);
  }

  void _layout(Size canvasSize) {
    final width = canvasSize.width;
    final height = canvasSize.height;
    _towerBounds = Rect.fromLTWH(0, 0, width, height);
    _barRect = Rect.fromLTWH(width * 0.12, height * 0.2, width * 0.76, 22);
  }

  void _configureCurrentFloor({
    bool emitSnapshot = true,
    bool emitDebugSnapshot = true,
    bool smoothTransition = false,
  }) {
    if (_barRect == Rect.zero) {
      return;
    }

    final floorState = floorSystem.buildFloor(
      floor: _currentFloor,
      currentRunCoins: _runCoins,
    );
    _currentDifficultyProfile = floorState.difficulty;
    final startRatio =
        (_random.nextDouble() * (1 - floorState.difficulty.safeZoneWidthFactor))
            .clamp(0.06, 0.9 - floorState.difficulty.safeZoneWidthFactor);

    towerComponent.configure(
      bounds: _towerBounds,
      floor: _currentFloor,
      visualIntensity: floorState.difficulty.visualIntensity,
      skin: _cosmeticLoadout.towerSkin,
      particleEffect: _cosmeticLoadout.particleEffect,
    );
    safeZoneComponent.configure(
      barRect: _barRect,
      barVisual: _cosmeticLoadout.timingBarSkin,
      startRatio: startRatio,
      safeWidthRatio: floorState.difficulty.safeZoneWidthFactor,
      greatWidthRatio: floorState.difficulty.greatZoneWidthFactor,
      perfectWidthRatio: floorState.difficulty.perfectZoneWidthFactor,
      visualIntensity: floorState.difficulty.visualIntensity,
      particleEffect: _cosmeticLoadout.particleEffect,
      preserveVisualState: smoothTransition,
    );
    markerComponent.configure(
      barRect: _barRect,
      speed: floorState.difficulty.markerSpeed,
      markerVisual: _cosmeticLoadout.markerSkin,
      particleEffect: _cosmeticLoadout.particleEffect,
      preserveMomentum: smoothTransition,
    );

    if (!emitSnapshot) {
      if (emitDebugSnapshot) {
        _setDebugSnapshot(lastHitQuality: debugState.value.lastHitQuality);
      }
      return;
    }

    _setSnapshot(
      phase: RunPhase.active,
      nextReward: floorState.reward,
      lastHitQuality: null,
    );
  }

  void _setSnapshot({
    required RunPhase phase,
    int? nextReward,
    HitQuality? lastHitQuality,
  }) {
    runState.value = RunSnapshot(
      currentFloor: _currentFloor,
      highestFloorReached: _highestFloorReached,
      runCoins: _runCoins,
      nextReward: nextReward ?? rewardSystem.rewardForFloor(_currentFloor),
      phase: phase,
      canContinue: !_continueUsed,
      lastHitQuality: lastHitQuality,
    );
    _setDebugSnapshot(lastHitQuality: lastHitQuality);
  }

  void _setDebugSnapshot({HitQuality? lastHitQuality}) {
    debugState.value = GameplayDebugSnapshot(
      currentFloor: _currentFloor,
      markerSpeed: _currentDifficultyProfile.markerSpeed,
      safeZoneWidth: _currentDifficultyProfile.safeZoneWidthFactor,
      perfectZoneWidth: _currentDifficultyProfile.perfectZoneWidthFactor,
      runCoins: _runCoins,
      lastHitQuality: lastHitQuality,
    );
  }
}
