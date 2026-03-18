import 'package:flutter/material.dart';

import '../../services/ad_service.dart';
import '../../services/analytics_service.dart';
import '../../services/cosmetic_catalog.dart';
import '../../services/purchase_service.dart';
import '../../services/retention_models.dart';
import '../../services/retention_service.dart';
import '../../services/save_service.dart';
import '../widgets/coin_display.dart';
import '../widgets/premium_panel.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_background.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.saveService,
    required this.adService,
    required this.analyticsService,
    required this.purchaseService,
    required this.retentionService,
    super.key,
  });

  final SaveService saveService;
  final AdService adService;
  final AnalyticsService analyticsService;
  final PurchaseService purchaseService;
  final RetentionService retentionService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PlayerProgress _progress;
  RetentionSnapshot? _retention;
  bool _missionsExpanded = false;
  bool _achievementsExpanded = false;

  @override
  void initState() {
    super.initState();
    _progress = widget.saveService.loadProgress();
    _initializeRetention();
  }

  Future<void> _initializeRetention() async {
    final retention = await widget.retentionService.checkIn();
    if (!mounted) {
      return;
    }

    setState(() {
      _progress = widget.saveService.loadProgress();
      _retention = retention;
    });
  }

  Future<void> _reloadProgress() async {
    final retention = await widget.retentionService.loadSnapshot();
    if (!mounted) {
      return;
    }

    setState(() {
      _progress = widget.saveService.loadProgress();
      _retention = retention;
    });
  }

  Future<void> _startRun() async {
    widget.analyticsService.trackEvent(
      name: 'play_tapped',
      category: AnalyticsEventCategory.navigation,
    );
    await widget.adService.maybeShowInterstitial();
    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          saveService: widget.saveService,
          adService: widget.adService,
          analyticsService: widget.analyticsService,
          retentionService: widget.retentionService,
        ),
      ),
    );

    await _reloadProgress();
  }

  Future<void> _openShop() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShopScreen(saveService: widget.saveService),
      ),
    );

    await _reloadProgress();
  }

  Future<void> _removeAds() async {
    if (_progress.removeAds) {
      return;
    }

    final result = await widget.purchaseService.buyRemoveAds();
    if (result == PurchaseResult.purchased ||
        result == PurchaseResult.alreadyOwned) {
      await _reloadProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundVisual = CosmeticCatalog.backgroundById(
      _progress.selectedBackgroundTheme,
    );

    return Scaffold(
      body: ScreenBackground(
        gradientColors: backgroundVisual.homeGradient,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const <Widget>[
                        Text(
                          'One More Floor',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            height: 0.94,
                            letterSpacing: -1.1,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Precision, greed, and one more chance to climb higher.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF53627C),
                            height: 1.42,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PremiumPanel(
                    padding: const EdgeInsets.all(6),
                    radius: 18,
                    fillColor: Colors.white.withValues(alpha: 0.66),
                    child: IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.tune_rounded),
                      color: const Color(0xFF43526C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  CoinDisplay(coins: _progress.totalCoins),
                  const SizedBox(width: 12),
                  _StatPill(
                    label: 'Best Floor',
                    value: '${_progress.bestFloor}',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_retention != null) ...<Widget>[
                _StreakCard(streak: _retention!.streak),
                const SizedBox(height: 16),
                _CollapsibleCard(
                  title: 'Daily Missions',
                  subtitle:
                      'Fresh objectives every day to keep the climb moving.',
                  expanded: _missionsExpanded,
                  onToggle: () {
                    setState(() {
                      _missionsExpanded = !_missionsExpanded;
                    });
                  },
                  child: _DailyMissionsContent(
                    missions: _retention!.dailyMissions,
                  ),
                ),
                const SizedBox(height: 16),
                _CollapsibleCard(
                  title: 'Achievements',
                  subtitle: 'Long-term milestones worth chasing over time.',
                  expanded: _achievementsExpanded,
                  onToggle: () {
                    setState(() {
                      _achievementsExpanded = !_achievementsExpanded;
                    });
                  },
                  child: _AchievementsContent(
                    achievements: _retention!.achievements,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              PremiumPanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Climb until your nerve breaks.',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tap inside the safe zone. Every floor grows harder, every success grows more valuable.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF57657E),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Play',
                      icon: Icons.play_arrow_rounded,
                      expanded: true,
                      onPressed: _startRun,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: PrimaryButton(
                            label: 'Shop',
                            isSecondary: true,
                            expanded: true,
                            onPressed: _openShop,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            label: _progress.removeAds
                                ? 'Ads Removed'
                                : 'Remove Ads',
                            isSecondary: true,
                            expanded: true,
                            onPressed: _progress.removeAds ? null : _removeAds,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final LoginStreakStatus streak;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFFFE8B9), Color(0xFFF4B96E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(0xFFF4B96E).withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Day ${streak.currentStreak} login streak',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  streak.rewardClaimedToday
                      ? 'Today\'s reward claimed: ${streak.lastRewardCoins} coins'
                      : 'Next check-in reward: ${streak.nextRewardCoins} coins',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF687792),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsibleCard extends StatelessWidget {
  const _CollapsibleCard({
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF687792),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF687792),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: child,
            ),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
          ),
        ],
      ),
    );
  }
}

class _DailyMissionsContent extends StatelessWidget {
  const _DailyMissionsContent({required this.missions});

  final List<DailyMissionStatus> missions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (var index = 0; index < missions.length; index++) ...<Widget>[
          _MissionRow(mission: missions[index]),
          if (index < missions.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.mission});

  final DailyMissionStatus mission;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                mission.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              mission.rewarded ? 'Rewarded' : '${mission.rewardCoins} coins',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: mission.rewarded
                    ? const Color(0xFF3D8F6F)
                    : const Color(0xFF6A7A95),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          mission.description,
          style: const TextStyle(fontSize: 13, color: Color(0xFF687792)),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: mission.completion,
            minHeight: 8,
            backgroundColor: const Color(0xFFF0F4FA),
            valueColor: AlwaysStoppedAnimation<Color>(
              mission.rewarded
                  ? const Color(0xFF89D0AA)
                  : const Color(0xFF9CB9FF),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${mission.progress}/${mission.target}',
          style: const TextStyle(fontSize: 12, color: Color(0xFF7C8BA4)),
        ),
      ],
    );
  }
}

class _AchievementsContent extends StatelessWidget {
  const _AchievementsContent({required this.achievements});

  final List<AchievementStatus> achievements;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (var index = 0; index < achievements.length; index++) ...<Widget>[
          _AchievementRow(achievement: achievements[index]),
          if (index < achievements.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement});

  final AchievementStatus achievement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: achievement.unlocked
                ? const Color(0xFFFFEDB4)
                : const Color(0xFFF0F4FA),
          ),
          child: Icon(
            achievement.unlocked
                ? Icons.workspace_premium_rounded
                : Icons.radio_button_unchecked_rounded,
            color: achievement.unlocked
                ? const Color(0xFFE2A846)
                : const Color(0xFF9AA9C2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                achievement.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                achievement.description,
                style: const TextStyle(fontSize: 13, color: Color(0xFF687792)),
              ),
            ],
          ),
        ),
        Text(
          achievement.unlocked
              ? 'Unlocked'
              : '${achievement.progress}/${achievement.target}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: achievement.unlocked
                ? const Color(0xFF3D8F6F)
                : const Color(0xFF7C8BA4),
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PremiumPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        radius: 22,
        fillColor: Colors.white.withValues(alpha: 0.72),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF687792)),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
