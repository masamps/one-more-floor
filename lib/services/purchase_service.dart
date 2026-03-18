import 'save_service.dart';

enum PurchaseResult { purchased, cancelled, alreadyOwned }

class PurchaseService {
  PurchaseService({required SaveService saveService})
    : _saveService = saveService;

  final SaveService _saveService;

  Future<PurchaseResult> buyRemoveAds() async {
    final progress = _saveService.loadProgress();
    if (progress.removeAds) {
      return PurchaseResult.alreadyOwned;
    }

    // TODO: Wire this into the real platform billing flow.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await _saveService.setRemoveAds(true);
    return PurchaseResult.purchased;
  }
}
