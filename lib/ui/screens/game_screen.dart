import 'dart:async';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../game/hit_quality.dart';
import '../../game/one_more_floor_game.dart';
import '../../services/ad_service.dart';
import '../../services/analytics_service.dart';
import '../../services/cosmetic_catalog.dart';
import '../../services/retention_service.dart';
import '../../services/save_service.dart';
import '../widgets/coin_display.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    required this.saveService,
    required this.adService,
    required this.analyticsService,
    required this.retentionService,
    super.key,
  });

  final SaveService saveService;
  final AdService adService;
  final AnalyticsService analyticsService;
  final RetentionService retentionService;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final OneMoreFloorGame _game;
  late final BackgroundThemeVisual _backgroundVisual;
  late bool _onboardingVisible;
  bool _showingSummary = false;
  bool _onboardingCompletionQueued = false;
  bool _debugOverlayExpanded = false;
  int _lastTrackedActiveFloor = 0;
  Timer? _onboardingDismissTimer;

  @override
  void initState() {
    super.initState();
    final progress = widget.saveService.loadProgress();
    _backgroundVisual = CosmeticCatalog.backgroundById(
      progress.selectedBackgroundTheme,
    );
    _onboardingVisible = !widget.saveService.isOnboardingCompleted();
    _game =
        OneMoreFloorGame(
            cosmeticLoadout: CosmeticCatalog.loadoutFromProgress(progress),
          )
          ..onHitResolved = _handleHitResolved
          ..onRunResolved = _handleResolution;
    _game.runState.addListener(_handleRunStateChanged);
  }

  void _handleHitResolved(HitQuality quality) {
    widget.analyticsService.trackHitResolved(
      floor: _game.debugState.value.currentFloor,
      quality: quality,
      runCoins: _game.debugState.value.runCoins,
    );

    if (quality != HitQuality.perfect) {
      return;
    }

    widget.retentionService.recordHitQuality(quality);
  }

  Future<void> _handleResolution(RunResolution resolution) async {
    if (_showingSummary || !mounted) {
      return;
    }

    _showingSummary = true;
    widget.analyticsService.trackRunResolved(resolution: resolution);
    final previousProgress = widget.saveService.loadProgress();
    final bestFloorBeaten =
        resolution.floorsReached > previousProgress.bestFloor;
    final updatedProgress = await widget.saveService.updateBestFloor(
      resolution.floorsReached,
    );

    if (resolution.type == RunResolutionType.cashedOut) {
      await widget.saveService.addCoins(resolution.coinsEarned);
    }

    await widget.retentionService.recordRunOutcome(
      floorsReached: resolution.floorsReached,
      cashedOut: resolution.type == RunResolutionType.cashedOut,
      coinsEarned: resolution.coinsEarned,
    );

    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameOverScreen(
          floorsReached: resolution.floorsReached,
          coinsEarned: resolution.coinsEarned,
          bestFloor: updatedProgress.bestFloor,
          bestFloorBeaten: bestFloorBeaten,
          didFail: resolution.didFail,
          canContinue: resolution.canContinue,
          onContinue: resolution.canContinue
              ? () async {
                  final allowed = await widget.adService.showRewardedContinue();
                  if (!allowed || !mounted) {
                    return;
                  }

                  widget.analyticsService.trackContinueUsed(
                    floor: _game.debugState.value.currentFloor,
                  );
                  _game.continueAfterFailure();
                  Navigator.of(context).pop();
                }
              : null,
          onDoubleCoins: resolution.coinsEarned > 0
              ? () async {
                  final granted = await widget.adService
                      .showRewardedDoubleCoins();
                  if (granted) {
                    await widget.saveService.addCoins(resolution.coinsEarned);
                    await widget.retentionService.recordBonusCoins(
                      coins: resolution.coinsEarned,
                    );
                  }
                  return granted;
                }
              : null,
          onPlayAgain: () async {
            _game.startNewRun();
            if (mounted) {
              Navigator.of(context).pop();
            }
          },
          onHome: () async {
            if (!mounted) {
              return;
            }
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
      ),
    );

    _showingSummary = false;
  }

  @override
  void dispose() {
    _onboardingDismissTimer?.cancel();
    _game.runState.removeListener(_handleRunStateChanged);
    _game.onHitResolved = null;
    _game.onRunResolved = null;
    _game.debugState.dispose();
    _game.runState.dispose();
    _game.pauseEngine();
    super.dispose();
  }

  void _handleRunStateChanged() {
    final snapshot = _game.runState.value;

    if (!_onboardingVisible) {
      _trackDebugEvents(snapshot);
      return;
    }

    final stage = _onboardingStageFor(snapshot);
    if (stage == _OnboardingStage.cashOut) {
      _queueOnboardingCompletion();
    }
    _trackDebugEvents(snapshot);
  }

  void _trackDebugEvents(RunSnapshot snapshot) {
    if (snapshot.phase == RunPhase.failed ||
        snapshot.phase == RunPhase.resolved) {
      _lastTrackedActiveFloor = 0;
      return;
    }

    if (snapshot.phase == RunPhase.active &&
        snapshot.currentFloor != _lastTrackedActiveFloor) {
      if (snapshot.currentFloor == 1 &&
          snapshot.runCoins == 0 &&
          snapshot.highestFloorReached == 0) {
        widget.analyticsService.trackRunStarted(floor: snapshot.currentFloor);
      }
      widget.analyticsService.trackFloorConfigured(
        snapshot: _game.debugState.value,
      );
      _lastTrackedActiveFloor = snapshot.currentFloor;
    }
  }

  _OnboardingStage? _onboardingStageFor(RunSnapshot snapshot) {
    if (!_onboardingVisible) {
      return null;
    }

    if (snapshot.highestFloorReached == 0 &&
        snapshot.phase == RunPhase.active) {
      return _OnboardingStage.tap;
    }

    if (snapshot.highestFloorReached >= 1 &&
        snapshot.phase == RunPhase.awaitingChoice) {
      return _OnboardingStage.climb;
    }

    if (snapshot.highestFloorReached >= 1 &&
        snapshot.currentFloor >= 2 &&
        snapshot.phase == RunPhase.active &&
        snapshot.runCoins > 0) {
      return _OnboardingStage.cashOut;
    }

    return null;
  }

  void _queueOnboardingCompletion() {
    if (_onboardingCompletionQueued) {
      return;
    }

    _onboardingCompletionQueued = true;
    unawaited(widget.saveService.setOnboardingCompleted(true));
    _onboardingDismissTimer?.cancel();
    _onboardingDismissTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _onboardingVisible = false;
      });
    });
  }

  Future<void> _dismissOnboarding() async {
    _onboardingDismissTimer?.cancel();
    await widget.saveService.setOnboardingCompleted(true);
    if (!mounted) {
      return;
    }

    setState(() {
      _onboardingVisible = false;
      _onboardingCompletionQueued = true;
    });
  }

  void _handleTap(RunSnapshot snapshot) {
    switch (snapshot.phase) {
      case RunPhase.active:
        _game.stopMarker();
        return;
      case RunPhase.awaitingChoice:
      case RunPhase.failed:
      case RunPhase.ready:
      case RunPhase.resolved:
        return;
    }
  }

  void _handleCashOutPressed() {
    final snapshot = _game.runState.value;
    widget.analyticsService.trackCashOutRequested(
      floor: snapshot.currentFloor,
      runCoins: snapshot.runCoins,
    );
    _game.cashOut();
  }

  String? _contextMessageFor(
    RunSnapshot snapshot,
    _OnboardingStage? onboardingStage,
  ) {
    if (onboardingStage != null) {
      return null;
    }

    if (snapshot.phase == RunPhase.awaitingChoice) {
      return 'Clean hit. Next floor incoming.';
    }

    if (snapshot.highestFloorReached == 0 &&
        snapshot.phase == RunPhase.active) {
      return 'Tap to stop inside the glowing zone.';
    }

    if (snapshot.highestFloorReached < 2 &&
        snapshot.runCoins > 0 &&
        snapshot.phase == RunPhase.active) {
      return 'Cash Out stays available while you climb.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _backgroundVisual.gameGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _handleTap(_game.runState.value),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: RepaintBoundary(child: GameWidget(game: _game)),
                ),
                Positioned.fill(
                  child: ValueListenableBuilder<RunSnapshot>(
                    valueListenable: _game.runState,
                    builder: (context, snapshot, _) {
                      final onboardingStage = _onboardingStageFor(snapshot);
                      final contextMessage = _contextMessageFor(
                        snapshot,
                        onboardingStage,
                      );
                      return Stack(
                        children: <Widget>[
                          Positioned(
                            top: 18,
                            left: 18,
                            right: 18,
                            child: Row(
                              children: <Widget>[
                                _HudCard(
                                  title: 'Floor',
                                  value: '${snapshot.currentFloor}',
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CoinDisplay(
                                    coins: snapshot.runCoins,
                                    compact: true,
                                  ),
                                ),
                                if (snapshot.runCoins > 0 &&
                                    snapshot.phase != RunPhase.failed &&
                                    snapshot.phase !=
                                        RunPhase.resolved) ...<Widget>[
                                  const SizedBox(width: 12),
                                  _CashOutChip(
                                    onPressed: _handleCashOutPressed,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Positioned(
                            top: 92,
                            left: 18,
                            right: kDebugMode ? 168 : 18,
                            child: IgnorePointer(
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 288,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        child: snapshot.lastHitQuality == null
                                            ? const SizedBox.shrink()
                                            : _HitQualityPill(
                                                key: ValueKey<HitQuality?>(
                                                  snapshot.lastHitQuality,
                                                ),
                                                quality:
                                                    snapshot.lastHitQuality!,
                                              ),
                                      ),
                                      if (snapshot.lastHitQuality != null)
                                        const SizedBox(height: 10),
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        child: contextMessage == null
                                            ? const SizedBox.shrink()
                                            : _InstructionBanner(
                                                key: ValueKey<String>(
                                                  contextMessage,
                                                ),
                                                message: contextMessage,
                                              ),
                                      ),
                                      const SizedBox(height: 10),
                                      _NextRewardPill(
                                        reward: snapshot.nextReward,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 18,
                            right: 18,
                            bottom: 24,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.08),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: onboardingStage == null
                                  ? const SizedBox.shrink()
                                  : _OnboardingCard(
                                      key: ValueKey<_OnboardingStage>(
                                        onboardingStage,
                                      ),
                                      stage: onboardingStage,
                                      onDismiss: _dismissOnboarding,
                                    ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (kDebugMode)
                  Positioned(
                    top: 74,
                    right: 18,
                    child: _DeveloperOverlay(
                      debugState: _game.debugState,
                      expanded: _debugOverlayExpanded,
                      onToggle: () {
                        setState(() {
                          _debugOverlayExpanded = !_debugOverlayExpanded;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeveloperOverlay extends StatelessWidget {
  const _DeveloperOverlay({
    required this.debugState,
    required this.expanded,
    required this.onToggle,
  });

  final ValueListenable<GameplayDebugSnapshot> debugState;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GameplayDebugSnapshot>(
      valueListenable: debugState,
      builder: (context, snapshot, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            TextButton(
              onPressed: onToggle,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                backgroundColor: Colors.black.withValues(alpha: 0.22),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                expanded ? 'Hide Dev' : 'Dev',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 180),
              crossFadeState: expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                width: 220,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: DefaultTextStyle(
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Gameplay Debug',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _DebugRow(
                        label: 'Floor',
                        value: '${snapshot.currentFloor}',
                      ),
                      _DebugRow(
                        label: 'Marker',
                        value: snapshot.markerSpeed.toStringAsFixed(2),
                      ),
                      _DebugRow(
                        label: 'Safe',
                        value: snapshot.safeZoneWidth.toStringAsFixed(3),
                      ),
                      _DebugRow(
                        label: 'Perfect',
                        value: snapshot.perfectZoneWidth.toStringAsFixed(3),
                      ),
                      _DebugRow(
                        label: 'Run Coins',
                        value: '${snapshot.runCoins}',
                      ),
                      _DebugRow(
                        label: 'Hit',
                        value: snapshot.lastHitQuality?.name ?? 'none',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DebugRow extends StatelessWidget {
  const _DebugRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Text(label, style: const TextStyle(color: Color(0xFFC9D6EC))),
          const Spacer(),
          Text(value),
        ],
      ),
    );
  }
}

enum _OnboardingStage { tap, climb, cashOut }

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.stage,
    required this.onDismiss,
    super.key,
  });

  final _OnboardingStage stage;
  final Future<void> Function() onDismiss;

  @override
  Widget build(BuildContext context) {
    final title = switch (stage) {
      _OnboardingStage.tap => 'Tap to Stop',
      _OnboardingStage.climb => 'You Climbed',
      _OnboardingStage.cashOut => 'Cash Out Anytime',
    };
    final body = switch (stage) {
      _OnboardingStage.tap =>
        'Tap anywhere to stop the marker inside the glowing valid zone.',
      _OnboardingStage.climb =>
        'A clean hit clears the floor and adds coins to your current run.',
      _OnboardingStage.cashOut =>
        'Use Cash Out whenever you want to bank coins before a miss ends the run.',
    };
    final step = switch (stage) {
      _OnboardingStage.tap => 0,
      _OnboardingStage.climb => 1,
      _OnboardingStage.cashOut => 2,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A08101E),
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onDismiss,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      foregroundColor: const Color(0xFFD7E0F3),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: const TextStyle(
                  color: Color(0xFFE2EAF8),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: List<Widget>.generate(3, (index) {
                  final active = index <= step;
                  return Container(
                    width: active ? 18 : 8,
                    height: 8,
                    margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white.withValues(alpha: 0.92)
                          : Colors.white.withValues(alpha: 0.26),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionBanner extends StatelessWidget {
  const _InstructionBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}

class _NextRewardPill extends StatelessWidget {
  const _NextRewardPill({required this.reward});

  final int reward;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Text(
            'Next floor reward: $reward coins',
            style: const TextStyle(
              color: Color(0xFFD3DDEE),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _CashOutChip extends StatelessWidget {
  const _CashOutChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: Colors.white.withValues(alpha: 0.16),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: const Text(
        'Cash Out',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: -0.05,
        ),
      ),
    );
  }
}

class _HitQualityPill extends StatelessWidget {
  const _HitQualityPill({required this.quality, super.key});

  final HitQuality quality;

  @override
  Widget build(BuildContext context) {
    final label = switch (quality) {
      HitQuality.perfect => 'Perfect',
      HitQuality.great => 'Great',
      HitQuality.safe => 'Safe',
      HitQuality.fail => 'Miss',
    };
    final color = switch (quality) {
      HitQuality.perfect => const Color(0xFFFFF2B3),
      HitQuality.great => const Color(0xFFBEFFF1),
      HitQuality.safe => const Color(0xFFDDEEFF),
      HitQuality.fail => const Color(0xFFFFB3B3),
    };

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.scale(scale: value, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.38)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: color.withValues(alpha: 0.16),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }
}

class _HudCard extends StatelessWidget {
  const _HudCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(color: Color(0xFFD5DCEC), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
