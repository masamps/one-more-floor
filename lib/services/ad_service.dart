import 'dart:math';

import 'save_service.dart';

enum RewardedAdPlacement { continueRun, doubleCoinsAfterRun }

enum RewardedAdResult { completed, skipped, unavailable }

enum InterstitialAdResult { shown, skipped, disabled }

class AdService {
  AdService({required SaveService saveService, Random? random})
    : _saveService = saveService,
      _random = random ?? Random();

  final SaveService _saveService;
  final Random _random;

  Future<InterstitialAdResult> maybeShowInterstitial() async {
    final progress = _saveService.loadProgress();
    if (progress.removeAds) {
      return InterstitialAdResult.disabled;
    }

    var countdown = _saveService.loadInterstitialCountdown();
    if (countdown <= 0) {
      countdown = _nextInterstitialCountdown();
    }

    countdown -= 1;

    if (countdown <= 0) {
      await _showStubInterstitial();
      await _saveService.setInterstitialCountdown(_nextInterstitialCountdown());
      return InterstitialAdResult.shown;
    }

    await _saveService.setInterstitialCountdown(countdown);
    return InterstitialAdResult.skipped;
  }

  Future<RewardedAdResult> showRewardedAd(RewardedAdPlacement placement) async {
    switch (placement) {
      case RewardedAdPlacement.continueRun:
      case RewardedAdPlacement.doubleCoinsAfterRun:
        // TODO: Replace with a real rewarded ad SDK integration.
        await Future<void>.delayed(const Duration(milliseconds: 600));
        return RewardedAdResult.completed;
    }
  }

  Future<bool> showRewardedContinue() async {
    final result = await showRewardedAd(RewardedAdPlacement.continueRun);
    return result == RewardedAdResult.completed;
  }

  Future<bool> showRewardedDoubleCoins() async {
    final result = await showRewardedAd(
      RewardedAdPlacement.doubleCoinsAfterRun,
    );
    return result == RewardedAdResult.completed;
  }

  int _nextInterstitialCountdown() {
    return 2 + _random.nextInt(2);
  }

  Future<void> _showStubInterstitial() async {
    // TODO: Replace with a real interstitial ad SDK integration.
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}
