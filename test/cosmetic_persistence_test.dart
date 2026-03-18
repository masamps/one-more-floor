import 'package:flutter_test/flutter_test.dart';
import 'package:one_more_floor/services/cosmetic_catalog.dart';
import 'package:one_more_floor/services/save_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('SaveService persists owned and equipped cosmetic categories', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final saveService = SaveService();
    await saveService.init();

    await saveService.addCoins(100000);
    await saveService.unlockCosmetic('marker_cat_holo', cost: 35000);
    await saveService.unlockCosmetic('bar_galaxy', cost: 50000);
    await saveService.selectCosmetic(
      markerSkin: 'marker_cat_holo',
      timingBarSkin: 'bar_galaxy',
    );

    final progress = saveService.loadProgress();

    expect(progress.owns('marker_cat_holo'), isTrue);
    expect(progress.selectedMarkerSkin, 'marker_cat_holo');
    expect(progress.selectedTimingBarSkin, 'bar_galaxy');
  });

  test(
    'default cosmetic ownership includes marker and timing bar starters',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final saveService = SaveService();
      await saveService.init();

      final progress = saveService.loadProgress();

      expect(progress.owns(CosmeticCatalog.defaultMarkerSkinId), isTrue);
      expect(progress.owns(CosmeticCatalog.defaultTimingBarSkinId), isTrue);
    },
  );
}
