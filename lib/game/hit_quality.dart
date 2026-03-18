enum HitQuality { perfect, great, safe, fail }

extension HitQualityX on HitQuality {
  bool get isSuccess => this != HitQuality.fail;

  double get rewardMultiplier {
    switch (this) {
      case HitQuality.perfect:
        return 1.25;
      case HitQuality.great:
        return 1.10;
      case HitQuality.safe:
      case HitQuality.fail:
        return 1;
    }
  }
}
