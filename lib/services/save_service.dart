import 'package:shared_preferences/shared_preferences.dart';

import 'cosmetic_catalog.dart';
import 'player_progress.dart';

export 'player_progress.dart';

class SaveService {
  static const _coinsKey = 'total_coins';
  static const _bestFloorKey = 'best_floor';
  static const _removeAdsKey = 'remove_ads';
  static const _onboardingCompletedKey = 'onboarding_completed';
  static const _interstitialCountdownKey = 'interstitial_countdown';
  static const _ownedCosmeticsKey = 'owned_cosmetics';
  static const _selectedTowerSkinKey = 'selected_tower_skin';
  static const _selectedTimingBarSkinKey = 'selected_timing_bar_skin';
  static const _selectedMarkerSkinKey = 'selected_marker_skin';
  static const _selectedBackgroundThemeKey = 'selected_background_theme';
  static const _selectedParticleEffectKey = 'selected_particle_effect';

  late final SharedPreferences _preferences;

  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  PlayerProgress loadProgress() {
    return PlayerProgress(
      totalCoins: _preferences.getInt(_coinsKey) ?? 0,
      bestFloor: _preferences.getInt(_bestFloorKey) ?? 0,
      removeAds: _preferences.getBool(_removeAdsKey) ?? false,
      ownedCosmetics:
          _preferences.getStringList(_ownedCosmeticsKey) ?? const [],
      selectedTowerSkin:
          _preferences.getString(_selectedTowerSkinKey) ??
          CosmeticCatalog.defaultTowerSkinId,
      selectedTimingBarSkin:
          _preferences.getString(_selectedTimingBarSkinKey) ??
          CosmeticCatalog.defaultTimingBarSkinId,
      selectedMarkerSkin:
          _preferences.getString(_selectedMarkerSkinKey) ??
          CosmeticCatalog.defaultMarkerSkinId,
      selectedBackgroundTheme:
          _preferences.getString(_selectedBackgroundThemeKey) ??
          CosmeticCatalog.defaultBackgroundThemeId,
      selectedParticleEffect:
          _preferences.getString(_selectedParticleEffectKey) ??
          CosmeticCatalog.defaultParticleEffectId,
    );
  }

  Future<PlayerProgress> addCoins(int coins) async {
    final nextCoins = loadProgress().totalCoins + coins;
    await _preferences.setInt(_coinsKey, nextCoins);
    return loadProgress();
  }

  Future<PlayerProgress> updateBestFloor(int floor) async {
    final currentBest = _preferences.getInt(_bestFloorKey) ?? 0;
    if (floor > currentBest) {
      await _preferences.setInt(_bestFloorKey, floor);
    }
    return loadProgress();
  }

  Future<PlayerProgress> setRemoveAds(bool enabled) async {
    await _preferences.setBool(_removeAdsKey, enabled);
    return loadProgress();
  }

  bool isOnboardingCompleted() {
    return _preferences.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _preferences.setBool(_onboardingCompletedKey, completed);
  }

  int loadInterstitialCountdown() {
    return _preferences.getInt(_interstitialCountdownKey) ?? 0;
  }

  Future<void> setInterstitialCountdown(int value) async {
    await _preferences.setInt(_interstitialCountdownKey, value);
  }

  String? getString(String key) {
    return _preferences.getString(key);
  }

  Future<void> setString(String key, String value) async {
    await _preferences.setString(key, value);
  }

  Future<void> remove(String key) async {
    await _preferences.remove(key);
  }

  Future<PlayerProgress> unlockCosmetic(String itemId, {int cost = 0}) async {
    final progress = loadProgress();
    final owned = progress.ownedCosmetics.toSet();
    if (!owned.contains(itemId)) {
      if (cost > progress.totalCoins) {
        return progress;
      }
      if (cost > 0) {
        await _preferences.setInt(_coinsKey, progress.totalCoins - cost);
      }
      owned.add(itemId);
      await _preferences.setStringList(_ownedCosmeticsKey, owned.toList());
    }
    return loadProgress();
  }

  Future<PlayerProgress> selectCosmetic({
    String? towerSkin,
    String? timingBarSkin,
    String? markerSkin,
    String? backgroundTheme,
    String? particleEffect,
  }) async {
    final progress = loadProgress();

    if (towerSkin != null && !progress.owns(towerSkin)) {
      return progress;
    }
    if (timingBarSkin != null && !progress.owns(timingBarSkin)) {
      return progress;
    }
    if (markerSkin != null && !progress.owns(markerSkin)) {
      return progress;
    }
    if (backgroundTheme != null && !progress.owns(backgroundTheme)) {
      return progress;
    }
    if (particleEffect != null && !progress.owns(particleEffect)) {
      return progress;
    }

    if (towerSkin != null) {
      await _preferences.setString(_selectedTowerSkinKey, towerSkin);
    }
    if (timingBarSkin != null) {
      await _preferences.setString(_selectedTimingBarSkinKey, timingBarSkin);
    }
    if (markerSkin != null) {
      await _preferences.setString(_selectedMarkerSkinKey, markerSkin);
    }
    if (backgroundTheme != null) {
      await _preferences.setString(
        _selectedBackgroundThemeKey,
        backgroundTheme,
      );
    }
    if (particleEffect != null) {
      await _preferences.setString(_selectedParticleEffectKey, particleEffect);
    }
    return loadProgress();
  }
}
