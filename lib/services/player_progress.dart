class PlayerProgress {
  const PlayerProgress({
    required this.totalCoins,
    required this.bestFloor,
    required this.removeAds,
    required this.ownedCosmetics,
    required this.selectedTowerSkin,
    required this.selectedTimingBarSkin,
    required this.selectedMarkerSkin,
    required this.selectedBackgroundTheme,
    required this.selectedParticleEffect,
  });

  static const Set<String> _defaultOwned = <String>{
    'classic',
    'bar_minimal',
    'marker_circle',
    'sky_mist',
    'soft_glow',
  };

  final int totalCoins;
  final int bestFloor;
  final bool removeAds;
  final List<String> ownedCosmetics;
  final String selectedTowerSkin;
  final String selectedTimingBarSkin;
  final String selectedMarkerSkin;
  final String selectedBackgroundTheme;
  final String selectedParticleEffect;

  bool owns(String itemId) =>
      _defaultOwned.contains(itemId) || ownedCosmetics.contains(itemId);
}
