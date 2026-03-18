import 'package:flutter_test/flutter_test.dart';
import 'package:one_more_floor/services/ad_service.dart';
import 'package:one_more_floor/services/purchase_service.dart';
import 'package:one_more_floor/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AdService', () {
    test(
      'shows an interstitial every 2 to 3 runs when ads are enabled',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final saveService = SaveService();
        await saveService.init();
        final adService = AdService(saveService: saveService);

        final first = await adService.maybeShowInterstitial();
        final second = await adService.maybeShowInterstitial();
        final third = await adService.maybeShowInterstitial();

        expect(
          <InterstitialAdResult>[
            first,
            second,
            third,
          ].contains(InterstitialAdResult.shown),
          isTrue,
        );
      },
    );

    test(
      'keeps rewarded ads available even when remove ads is active',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'remove_ads': true,
        });
        final saveService = SaveService();
        await saveService.init();
        final adService = AdService(saveService: saveService);

        expect(
          await adService.maybeShowInterstitial(),
          InterstitialAdResult.disabled,
        );
        expect(await adService.showRewardedContinue(), isTrue);
        expect(await adService.showRewardedDoubleCoins(), isTrue);
      },
    );
  });

  group('PurchaseService', () {
    test('persistently enables remove ads', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final saveService = SaveService();
      await saveService.init();
      final purchaseService = PurchaseService(saveService: saveService);

      expect(await purchaseService.buyRemoveAds(), PurchaseResult.purchased);
      expect(saveService.loadProgress().removeAds, isTrue);
    });
  });
}
