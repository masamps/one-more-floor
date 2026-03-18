import 'dart:convert';
import 'dart:math';

import '../game/hit_quality.dart';
import 'retention_models.dart';
import 'save_service.dart';

class RetentionService {
  RetentionService({required SaveService saveService})
    : _saveService = saveService;

  static const _retentionStateKey = 'retention_state_v1';

  static const List<DailyMissionDefinition> _dailyMissionDefinitions =
      <DailyMissionDefinition>[
        DailyMissionDefinition(
          id: 'reach_floor_5',
          title: 'Reach Floor 5',
          description: 'Climb high enough to hit floor 5 in a run.',
          metric: DailyMissionMetric.reachFloor,
          target: 5,
          rewardCoins: 120,
        ),
        DailyMissionDefinition(
          id: 'cash_out_3',
          title: '3 Cash Outs',
          description: 'Play it smart and bank 3 runs.',
          metric: DailyMissionMetric.cashOuts,
          target: 3,
          rewardCoins: 100,
        ),
        DailyMissionDefinition(
          id: 'perfect_hits_5',
          title: '5 Perfect Hits',
          description: 'Land five perfect timings today.',
          metric: DailyMissionMetric.perfectHits,
          target: 5,
          rewardCoins: 140,
        ),
        DailyMissionDefinition(
          id: 'earn_500',
          title: 'Earn 500 Coins',
          description: 'Bank 500 coins across the day.',
          metric: DailyMissionMetric.coinsEarned,
          target: 500,
          rewardCoins: 180,
        ),
      ];

  static const List<AchievementDefinition> _achievementDefinitions =
      <AchievementDefinition>[
        AchievementDefinition(
          id: 'first_perfect',
          title: 'First Perfect',
          description: 'Land your very first perfect hit.',
          target: 1,
        ),
        AchievementDefinition(
          id: 'reach_floor_10',
          title: 'Floor 10',
          description: 'Reach floor 10 in any run.',
          target: 10,
        ),
        AchievementDefinition(
          id: 'earn_1000_coins',
          title: '1000 Coins Earned',
          description: 'Accumulate 1000 earned coins over time.',
          target: 1000,
        ),
      ];

  final SaveService _saveService;

  Future<RetentionSnapshot> checkIn({DateTime? now}) async {
    final date = _normalizedDate(now ?? DateTime.now());
    final state = await _loadState(date);

    int? grantedReward;
    if (state.lastCheckInDate != state.currentDateKey) {
      if (state.lastCheckInDate ==
          _dateKey(date.subtract(const Duration(days: 1)))) {
        state.currentStreak += 1;
      } else {
        state.currentStreak = 1;
      }

      grantedReward = _rewardForStreak(state.currentStreak);
      state.lastRewardCoins = grantedReward;
      state.lastCheckInDate = state.currentDateKey;
      await _saveService.addCoins(grantedReward);
    }

    await _persistState(state);
    return _toSnapshot(state, justGrantedStreakReward: grantedReward);
  }

  Future<RetentionSnapshot> loadSnapshot({DateTime? now}) async {
    final state = await _loadState(_normalizedDate(now ?? DateTime.now()));
    return _toSnapshot(state);
  }

  Future<RetentionSnapshot> recordHitQuality(
    HitQuality quality, {
    DateTime? now,
  }) async {
    final state = await _loadState(_normalizedDate(now ?? DateTime.now()));

    if (quality == HitQuality.perfect) {
      state.dailyPerfectHits += 1;
      state.lifetimePerfectHits += 1;
    }

    _refreshAchievements(state);
    await _applyMissionRewards(state);
    await _persistState(state);
    return _toSnapshot(state);
  }

  Future<RetentionSnapshot> recordRunOutcome({
    required int floorsReached,
    required bool cashedOut,
    required int coinsEarned,
    DateTime? now,
  }) async {
    final state = await _loadState(_normalizedDate(now ?? DateTime.now()));

    state.highestFloorReached = max(state.highestFloorReached, floorsReached);
    state.dailyHighestFloor = max(state.dailyHighestFloor, floorsReached);

    if (cashedOut) {
      state.dailyCashOuts += 1;
      state.lifetimeCashOuts += 1;
      state.dailyCoinsEarned += coinsEarned;
      state.lifetimeCoinsEarned += coinsEarned;
    }

    _refreshAchievements(state);
    await _applyMissionRewards(state);
    await _persistState(state);
    return _toSnapshot(state);
  }

  Future<RetentionSnapshot> recordBonusCoins({
    required int coins,
    DateTime? now,
  }) async {
    final state = await _loadState(_normalizedDate(now ?? DateTime.now()));
    state.dailyCoinsEarned += coins;
    state.lifetimeCoinsEarned += coins;

    _refreshAchievements(state);
    await _applyMissionRewards(state);
    await _persistState(state);
    return _toSnapshot(state);
  }

  Future<_RetentionState> _loadState(DateTime date) async {
    final currentDateKey = _dateKey(date);
    final raw = _saveService.getString(_retentionStateKey);
    final state = raw == null
        ? _RetentionState.initial(currentDateKey)
        : _RetentionState.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    if (state.currentDateKey != currentDateKey) {
      state.currentDateKey = currentDateKey;
      state.dailyHighestFloor = 0;
      state.dailyCashOuts = 0;
      state.dailyPerfectHits = 0;
      state.dailyCoinsEarned = 0;
      state.rewardedMissionIds.clear();
    }

    _refreshAchievements(state);
    return state;
  }

  Future<void> _applyMissionRewards(_RetentionState state) async {
    for (final definition in _dailyMissionDefinitions) {
      if (state.rewardedMissionIds.contains(definition.id)) {
        continue;
      }

      if (_progressForMission(definition, state) < definition.target) {
        continue;
      }

      state.rewardedMissionIds.add(definition.id);
      await _saveService.addCoins(definition.rewardCoins);
    }
  }

  void _refreshAchievements(_RetentionState state) {
    if (state.lifetimePerfectHits >= 1) {
      state.unlockedAchievementIds.add('first_perfect');
    }
    if (state.highestFloorReached >= 10) {
      state.unlockedAchievementIds.add('reach_floor_10');
    }
    if (state.lifetimeCoinsEarned >= 1000) {
      state.unlockedAchievementIds.add('earn_1000_coins');
    }
  }

  Future<void> _persistState(_RetentionState state) async {
    await _saveService.setString(
      _retentionStateKey,
      jsonEncode(state.toJson()),
    );
  }

  RetentionSnapshot _toSnapshot(
    _RetentionState state, {
    int? justGrantedStreakReward,
  }) {
    final missions = _dailyMissionDefinitions.map((definition) {
      return DailyMissionStatus(
        id: definition.id,
        title: definition.title,
        description: definition.description,
        target: definition.target,
        progress: _progressForMission(definition, state),
        rewardCoins: definition.rewardCoins,
        rewarded: state.rewardedMissionIds.contains(definition.id),
      );
    }).toList();

    final achievements = _achievementDefinitions.map((definition) {
      return AchievementStatus(
        id: definition.id,
        title: definition.title,
        description: definition.description,
        progress: _progressForAchievement(definition.id, state),
        target: definition.target,
        unlocked: state.unlockedAchievementIds.contains(definition.id),
      );
    }).toList();

    return RetentionSnapshot(
      dailyMissions: missions,
      streak: LoginStreakStatus(
        currentStreak: state.currentStreak,
        lastRewardCoins: state.lastRewardCoins,
        rewardClaimedToday: state.lastCheckInDate == state.currentDateKey,
        nextRewardCoins: _rewardForStreak(state.currentStreak + 1),
      ),
      achievements: achievements,
      justGrantedStreakReward: justGrantedStreakReward,
    );
  }

  int _progressForMission(
    DailyMissionDefinition definition,
    _RetentionState state,
  ) {
    switch (definition.metric) {
      case DailyMissionMetric.reachFloor:
        return state.dailyHighestFloor;
      case DailyMissionMetric.cashOuts:
        return state.dailyCashOuts;
      case DailyMissionMetric.perfectHits:
        return state.dailyPerfectHits;
      case DailyMissionMetric.coinsEarned:
        return state.dailyCoinsEarned;
    }
  }

  int _progressForAchievement(String id, _RetentionState state) {
    switch (id) {
      case 'first_perfect':
        return state.lifetimePerfectHits;
      case 'reach_floor_10':
        return state.highestFloorReached;
      case 'earn_1000_coins':
        return state.lifetimeCoinsEarned;
      default:
        return 0;
    }
  }

  int _rewardForStreak(int streak) {
    final normalized = streak.clamp(1, 7);
    return 25 + (normalized - 1) * 15;
  }

  DateTime _normalizedDate(DateTime input) {
    return DateTime(input.year, input.month, input.day);
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _RetentionState {
  _RetentionState({
    required this.currentDateKey,
    required this.lastCheckInDate,
    required this.currentStreak,
    required this.lastRewardCoins,
    required this.dailyHighestFloor,
    required this.dailyCashOuts,
    required this.dailyPerfectHits,
    required this.dailyCoinsEarned,
    required this.highestFloorReached,
    required this.lifetimeCashOuts,
    required this.lifetimePerfectHits,
    required this.lifetimeCoinsEarned,
    required this.rewardedMissionIds,
    required this.unlockedAchievementIds,
  });

  factory _RetentionState.initial(String currentDateKey) {
    return _RetentionState(
      currentDateKey: currentDateKey,
      lastCheckInDate: '',
      currentStreak: 0,
      lastRewardCoins: 0,
      dailyHighestFloor: 0,
      dailyCashOuts: 0,
      dailyPerfectHits: 0,
      dailyCoinsEarned: 0,
      highestFloorReached: 0,
      lifetimeCashOuts: 0,
      lifetimePerfectHits: 0,
      lifetimeCoinsEarned: 0,
      rewardedMissionIds: <String>{},
      unlockedAchievementIds: <String>{},
    );
  }

  factory _RetentionState.fromJson(Map<String, dynamic> json) {
    return _RetentionState(
      currentDateKey: json['currentDateKey'] as String? ?? '',
      lastCheckInDate: json['lastCheckInDate'] as String? ?? '',
      currentStreak: json['currentStreak'] as int? ?? 0,
      lastRewardCoins: json['lastRewardCoins'] as int? ?? 0,
      dailyHighestFloor: json['dailyHighestFloor'] as int? ?? 0,
      dailyCashOuts: json['dailyCashOuts'] as int? ?? 0,
      dailyPerfectHits: json['dailyPerfectHits'] as int? ?? 0,
      dailyCoinsEarned: json['dailyCoinsEarned'] as int? ?? 0,
      highestFloorReached: json['highestFloorReached'] as int? ?? 0,
      lifetimeCashOuts: json['lifetimeCashOuts'] as int? ?? 0,
      lifetimePerfectHits: json['lifetimePerfectHits'] as int? ?? 0,
      lifetimeCoinsEarned: json['lifetimeCoinsEarned'] as int? ?? 0,
      rewardedMissionIds: Set<String>.from(
        json['rewardedMissionIds'] as List<dynamic>? ?? const <dynamic>[],
      ),
      unlockedAchievementIds: Set<String>.from(
        json['unlockedAchievementIds'] as List<dynamic>? ?? const <dynamic>[],
      ),
    );
  }

  String currentDateKey;
  String lastCheckInDate;
  int currentStreak;
  int lastRewardCoins;
  int dailyHighestFloor;
  int dailyCashOuts;
  int dailyPerfectHits;
  int dailyCoinsEarned;
  int highestFloorReached;
  int lifetimeCashOuts;
  int lifetimePerfectHits;
  int lifetimeCoinsEarned;
  Set<String> rewardedMissionIds;
  Set<String> unlockedAchievementIds;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'currentDateKey': currentDateKey,
      'lastCheckInDate': lastCheckInDate,
      'currentStreak': currentStreak,
      'lastRewardCoins': lastRewardCoins,
      'dailyHighestFloor': dailyHighestFloor,
      'dailyCashOuts': dailyCashOuts,
      'dailyPerfectHits': dailyPerfectHits,
      'dailyCoinsEarned': dailyCoinsEarned,
      'highestFloorReached': highestFloorReached,
      'lifetimeCashOuts': lifetimeCashOuts,
      'lifetimePerfectHits': lifetimePerfectHits,
      'lifetimeCoinsEarned': lifetimeCoinsEarned,
      'rewardedMissionIds': rewardedMissionIds.toList(),
      'unlockedAchievementIds': unlockedAchievementIds.toList(),
    };
  }
}
