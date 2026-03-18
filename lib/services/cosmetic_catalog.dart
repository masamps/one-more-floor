import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'player_progress.dart';

class CosmeticCatalog {
  static const String defaultTowerSkinId = 'classic';
  static const String defaultTimingBarSkinId = 'bar_minimal';
  static const String defaultMarkerSkinId = 'marker_circle';
  static const String defaultBackgroundThemeId = 'sky_mist';
  static const String defaultParticleEffectId = 'soft_glow';

  static const List<CosmeticItem> towerSkins = <CosmeticItem>[
    CosmeticItem(
      id: defaultTowerSkinId,
      category: CosmeticCategory.towerSkin,
      name: 'Classic',
      description: 'Clean stacked glass with a cool white finish.',
      rarity: CosmeticRarity.common,
      cost: 0,
      accent: Color(0xFFD8E5FF),
      secondaryAccent: Color(0xFFFFFFFF),
    ),
    CosmeticItem(
      id: 'tower_glass',
      category: CosmeticCategory.towerSkin,
      name: 'Glass Stack',
      description: 'Frosted layers with airy edges.',
      rarity: CosmeticRarity.common,
      cost: 200,
      accent: Color(0xFFCDEBFF),
      secondaryAccent: Color(0xFFF4FBFF),
    ),
    CosmeticItem(
      id: 'tower_mint',
      category: CosmeticCategory.towerSkin,
      name: 'Mint Alloy',
      description: 'Soft mint reflections with a calm premium feel.',
      rarity: CosmeticRarity.common,
      cost: 500,
      accent: Color(0xFFBDF2D7),
      secondaryAccent: Color(0xFFEFFFF7),
    ),
    CosmeticItem(
      id: 'tower_graphite',
      category: CosmeticCategory.towerSkin,
      name: 'Graphite Tiers',
      description: 'Smoked stone tones for a more grounded climb.',
      rarity: CosmeticRarity.rare,
      cost: 1500,
      accent: Color(0xFF5E6B81),
      secondaryAccent: Color(0xFFCBD2DE),
    ),
    CosmeticItem(
      id: 'tower_ivory_mirror',
      category: CosmeticCategory.towerSkin,
      name: 'Ivory Mirror',
      description: 'Warm porcelain layers with polished highlights.',
      rarity: CosmeticRarity.epic,
      cost: 3000,
      accent: Color(0xFFF1E9DD),
      secondaryAccent: Color(0xFFFFFFFF),
    ),
    CosmeticItem(
      id: 'tower_obsidian',
      category: CosmeticCategory.towerSkin,
      name: 'Obsidian Monolith',
      description: 'A dark high-contrast tower with restrained shine.',
      rarity: CosmeticRarity.legendary,
      cost: 12000,
      accent: Color(0xFF1A1F2B),
      secondaryAccent: Color(0xFF4B5569),
      featured: true,
    ),
  ];

  static const List<CosmeticItem> timingBarSkins = <CosmeticItem>[
    CosmeticItem(
      id: defaultTimingBarSkinId,
      category: CosmeticCategory.timingBarSkin,
      name: 'Solid Minimal',
      description: 'A calm clean bar with soft white contrast.',
      rarity: CosmeticRarity.common,
      cost: 0,
      accent: Color(0xFFDCE6F7),
      secondaryAccent: Color(0xFFFFFFFF),
    ),
    CosmeticItem(
      id: 'bar_gradient',
      category: CosmeticCategory.timingBarSkin,
      name: 'Prism Gradient',
      description: 'Subtle blue-violet tones with smooth depth.',
      rarity: CosmeticRarity.rare,
      cost: 900,
      accent: Color(0xFF9DB7FF),
      secondaryAccent: Color(0xFFD6DEFF),
    ),
    CosmeticItem(
      id: 'bar_frosted',
      category: CosmeticCategory.timingBarSkin,
      name: 'Frosted Glass',
      description: 'A translucent bar with luminous glass edges.',
      rarity: CosmeticRarity.rare,
      cost: 1500,
      accent: Color(0xFFBEE7FF),
      secondaryAccent: Color(0xFFF5FBFF),
    ),
    CosmeticItem(
      id: 'bar_chrome',
      category: CosmeticCategory.timingBarSkin,
      name: 'Chrome',
      description: 'Metallic reflections with a crisp silver sheen.',
      rarity: CosmeticRarity.epic,
      cost: 3000,
      accent: Color(0xFFA1AAB8),
      secondaryAccent: Color(0xFFE6ECF4),
    ),
    CosmeticItem(
      id: 'bar_aurora',
      category: CosmeticCategory.timingBarSkin,
      name: 'Aurora',
      description: 'Northern-light color flow over a premium shell.',
      rarity: CosmeticRarity.legendary,
      cost: 8000,
      accent: Color(0xFF74F1D0),
      secondaryAccent: Color(0xFF9DB4FF),
    ),
    CosmeticItem(
      id: 'bar_titanium',
      category: CosmeticCategory.timingBarSkin,
      name: 'Black Titanium Bar',
      description: 'Sharp black metal with understated power.',
      rarity: CosmeticRarity.legendary,
      cost: 12000,
      accent: Color(0xFF2B3140),
      secondaryAccent: Color(0xFF80889A),
      featured: true,
    ),
    CosmeticItem(
      id: 'bar_holographic',
      category: CosmeticCategory.timingBarSkin,
      name: 'Holographic',
      description: 'Iridescent light shifts across every timing window.',
      rarity: CosmeticRarity.mythic,
      cost: 20000,
      accent: Color(0xFF9BE8FF),
      secondaryAccent: Color(0xFFFFA6EE),
      featured: true,
    ),
    CosmeticItem(
      id: 'bar_galaxy',
      category: CosmeticCategory.timingBarSkin,
      name: 'Galaxy Bar',
      description: 'Deep-space gradients with nebula glow for long-term chase.',
      rarity: CosmeticRarity.mythic,
      cost: 50000,
      accent: Color(0xFF7B86FF),
      secondaryAccent: Color(0xFFFF8BD6),
      featured: true,
    ),
  ];

  static const List<CosmeticItem> markerSkins = <CosmeticItem>[
    CosmeticItem(
      id: defaultMarkerSkinId,
      category: CosmeticCategory.markerSkin,
      name: 'Circle',
      description: 'A precise circular marker with classic clarity.',
      rarity: CosmeticRarity.common,
      cost: 0,
      accent: Color(0xFFFFFFFF),
      secondaryAccent: Color(0xFFDDE8FF),
    ),
    CosmeticItem(
      id: 'marker_rounded_square',
      category: CosmeticCategory.markerSkin,
      name: 'Rounded Square',
      description: 'Balanced geometry with softened corners.',
      rarity: CosmeticRarity.common,
      cost: 200,
      accent: Color(0xFFFFFFFF),
      secondaryAccent: Color(0xFFCFE0FF),
    ),
    CosmeticItem(
      id: 'marker_diamond',
      category: CosmeticCategory.markerSkin,
      name: 'Diamond',
      description: 'A faceted minimalist indicator with crisp edges.',
      rarity: CosmeticRarity.common,
      cost: 500,
      accent: Color(0xFFF7FBFF),
      secondaryAccent: Color(0xFFB7D5FF),
    ),
    CosmeticItem(
      id: 'marker_star',
      category: CosmeticCategory.markerSkin,
      name: 'Star',
      description: 'A bright five-point silhouette with elegant motion.',
      rarity: CosmeticRarity.rare,
      cost: 900,
      accent: Color(0xFFFFF4C4),
      secondaryAccent: Color(0xFFFFE08D),
    ),
    CosmeticItem(
      id: 'marker_moon',
      category: CosmeticCategory.markerSkin,
      name: 'Moon',
      description: 'A polished crescent with a calm premium profile.',
      rarity: CosmeticRarity.rare,
      cost: 1500,
      accent: Color(0xFFF4F7FF),
      secondaryAccent: Color(0xFFD7DCFF),
    ),
    CosmeticItem(
      id: 'marker_crown',
      category: CosmeticCategory.markerSkin,
      name: 'Crown',
      description: 'A regal crown silhouette with restrained shine.',
      rarity: CosmeticRarity.epic,
      cost: 5000,
      accent: Color(0xFFFFEAB0),
      secondaryAccent: Color(0xFFFFCC62),
    ),
    CosmeticItem(
      id: 'marker_cat_premium',
      category: CosmeticCategory.markerSkin,
      name: 'Cat Icon Premium',
      description: 'A minimalist cat head built to feel playful and refined.',
      rarity: CosmeticRarity.legendary,
      cost: 8000,
      accent: Color(0xFFF3F7FF),
      secondaryAccent: Color(0xFFD2DFFF),
      featured: true,
    ),
    CosmeticItem(
      id: 'marker_cat_golden',
      category: CosmeticCategory.markerSkin,
      name: 'Golden Cat',
      description: 'Warm metallic cat icon for collectors chasing prestige.',
      rarity: CosmeticRarity.mythic,
      cost: 20000,
      accent: Color(0xFFFFE69A),
      secondaryAccent: Color(0xFFFFBF3F),
      featured: true,
    ),
    CosmeticItem(
      id: 'marker_cat_holo',
      category: CosmeticCategory.markerSkin,
      name: 'Holographic Cat',
      description: 'An iridescent cat icon designed as a signature flex item.',
      rarity: CosmeticRarity.mythic,
      cost: 35000,
      accent: Color(0xFF9BF5FF),
      secondaryAccent: Color(0xFFFFA2E8),
      featured: true,
    ),
  ];

  static const List<CosmeticItem> backgroundThemes = <CosmeticItem>[
    CosmeticItem(
      id: defaultBackgroundThemeId,
      category: CosmeticCategory.backgroundTheme,
      name: 'Sky Mist',
      description: 'The clean airy default palette.',
      rarity: CosmeticRarity.common,
      cost: 0,
      accent: Color(0xFFE7EFFB),
      secondaryAccent: Color(0xFFDCE7F8),
    ),
    CosmeticItem(
      id: 'bg_sunset',
      category: CosmeticCategory.backgroundTheme,
      name: 'Soft Sunset',
      description: 'Warm blush tones with a gentle evening fade.',
      rarity: CosmeticRarity.common,
      cost: 500,
      accent: Color(0xFFF3C6A6),
      secondaryAccent: Color(0xFFE6A4B4),
    ),
    CosmeticItem(
      id: 'bg_nightfall',
      category: CosmeticCategory.backgroundTheme,
      name: 'Nightfall',
      description: 'A deep blue gradient with quiet focus.',
      rarity: CosmeticRarity.rare,
      cost: 900,
      accent: Color(0xFF233F6A),
      secondaryAccent: Color(0xFF16263F),
    ),
    CosmeticItem(
      id: 'bg_pearl_dawn',
      category: CosmeticCategory.backgroundTheme,
      name: 'Pearl Dawn',
      description: 'Pearl tones and cream light for a soft luxury look.',
      rarity: CosmeticRarity.epic,
      cost: 3000,
      accent: Color(0xFFF7E7DE),
      secondaryAccent: Color(0xFFE8D9F4),
    ),
    CosmeticItem(
      id: 'bg_obsidian_bloom',
      category: CosmeticCategory.backgroundTheme,
      name: 'Obsidian Bloom',
      description: 'Dark florals and low-key color bloom.',
      rarity: CosmeticRarity.legendary,
      cost: 12000,
      accent: Color(0xFF342744),
      secondaryAccent: Color(0xFF111827),
    ),
    CosmeticItem(
      id: 'bg_lunar_silk',
      category: CosmeticCategory.backgroundTheme,
      name: 'Lunar Silk',
      description: 'A silky moonlit palette reserved for dedicated climbers.',
      rarity: CosmeticRarity.mythic,
      cost: 20000,
      accent: Color(0xFFC7D8FF),
      secondaryAccent: Color(0xFFF0D7FF),
      featured: true,
    ),
  ];

  static const List<CosmeticItem> particleEffects = <CosmeticItem>[
    CosmeticItem(
      id: defaultParticleEffectId,
      category: CosmeticCategory.particleEffect,
      name: 'Soft Glow',
      description: 'Gentle bloom around successful hits.',
      rarity: CosmeticRarity.common,
      cost: 0,
      accent: Color(0xFFD8F4FF),
      secondaryAccent: Color(0xFFFFF3B0),
    ),
    CosmeticItem(
      id: 'fx_spark',
      category: CosmeticCategory.particleEffect,
      name: 'Spark Dust',
      description: 'Warm particles for lighter celebratory hits.',
      rarity: CosmeticRarity.common,
      cost: 200,
      accent: Color(0xFFFFE29A),
      secondaryAccent: Color(0xFFFFF7DB),
    ),
    CosmeticItem(
      id: 'fx_trail',
      category: CosmeticCategory.particleEffect,
      name: 'Light Trail',
      description: 'Cool shimmering highlights with a clean fade.',
      rarity: CosmeticRarity.rare,
      cost: 900,
      accent: Color(0xFFBCEBFF),
      secondaryAccent: Color(0xFFDBF7FF),
    ),
    CosmeticItem(
      id: 'fx_velvet',
      category: CosmeticCategory.particleEffect,
      name: 'Velvet Shimmer',
      description: 'Soft luxe shimmer with blush-toned highlights.',
      rarity: CosmeticRarity.rare,
      cost: 1500,
      accent: Color(0xFFFFD2E9),
      secondaryAccent: Color(0xFFFFF1F8),
    ),
    CosmeticItem(
      id: 'fx_prism',
      category: CosmeticCategory.particleEffect,
      name: 'Prism Burst',
      description: 'Sharper iridescent glow for high-grade clears.',
      rarity: CosmeticRarity.epic,
      cost: 5000,
      accent: Color(0xFFB9D9FF),
      secondaryAccent: Color(0xFFFFD2F8),
    ),
    CosmeticItem(
      id: 'fx_royal_aura',
      category: CosmeticCategory.particleEffect,
      name: 'Royal Aura',
      description: 'A majestic premium aura made to anchor long-term goals.',
      rarity: CosmeticRarity.mythic,
      cost: 35000,
      accent: Color(0xFFFFD77A),
      secondaryAccent: Color(0xFFB489FF),
      featured: true,
    ),
  ];

  static List<CosmeticItem> get allItems => <CosmeticItem>[
    ...towerSkins,
    ...timingBarSkins,
    ...markerSkins,
    ...backgroundThemes,
    ...particleEffects,
  ];

  static List<CosmeticItem> get featuredItems =>
      allItems.where((item) => item.featured).toList(growable: false);

  static CosmeticItem itemById(String id) {
    return allItems.firstWhere(
      (item) => item.id == id,
      orElse: () => allItems.first,
    );
  }

  static BackgroundThemeVisual backgroundById(String id) {
    switch (id) {
      case 'bg_sunset':
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFFFF1E2),
            Color(0xFFF3D1C7),
            Color(0xFFE7BACF),
          ],
          gameGradient: <Color>[
            Color(0xFF3E2242),
            Color(0xFF8E4969),
            Color(0xFFE09C73),
          ],
        );
      case 'bg_nightfall':
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFE8EEF7),
            Color(0xFFD6E1F0),
            Color(0xFFC7D4E8),
          ],
          gameGradient: <Color>[
            Color(0xFF0B1322),
            Color(0xFF16243A),
            Color(0xFF274665),
          ],
        );
      case 'bg_pearl_dawn':
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFFFF7F1),
            Color(0xFFF2E7F8),
            Color(0xFFE5E8FA),
          ],
          gameGradient: <Color>[
            Color(0xFF35273D),
            Color(0xFF6D5682),
            Color(0xFFCF9E8F),
          ],
        );
      case 'bg_obsidian_bloom':
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFF1EEF6),
            Color(0xFFE5DDED),
            Color(0xFFD3CBDE),
          ],
          gameGradient: <Color>[
            Color(0xFF120F1A),
            Color(0xFF2A2236),
            Color(0xFF4B335B),
          ],
        );
      case 'bg_lunar_silk':
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFF7F9FF),
            Color(0xFFE4EAFF),
            Color(0xFFF0DFFF),
          ],
          gameGradient: <Color>[
            Color(0xFF141B2F),
            Color(0xFF3B4E7A),
            Color(0xFF8D78C9),
          ],
        );
      case defaultBackgroundThemeId:
      default:
        return const BackgroundThemeVisual(
          homeGradient: <Color>[
            Color(0xFFF5F8FF),
            Color(0xFFE7EFFB),
            Color(0xFFDCE7F8),
          ],
          gameGradient: <Color>[
            Color(0xFF0F1A2C),
            Color(0xFF1B3356),
            Color(0xFF2D537B),
          ],
        );
    }
  }

  static TowerSkinVisual towerSkinById(String id) {
    switch (id) {
      case 'tower_glass':
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFFCDEBFF), ui.Color(0xFFF4FBFF)],
          shadowGlow: ui.Color(0x99C9F0FF),
        );
      case 'tower_mint':
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFFBDF2D7), ui.Color(0xFFEFFFF7)],
          shadowGlow: ui.Color(0x99C8FFD9),
        );
      case 'tower_graphite':
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFF667388), ui.Color(0xFFD9E0EA)],
          shadowGlow: ui.Color(0x886B7894),
        );
      case 'tower_ivory_mirror':
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFFF7F0E7), ui.Color(0xFFFFFFFF)],
          shadowGlow: ui.Color(0x99F2DDC6),
        );
      case 'tower_obsidian':
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFF1B2130), ui.Color(0xFF495163)],
          shadowGlow: ui.Color(0x88909AB1),
        );
      case defaultTowerSkinId:
      default:
        return const TowerSkinVisual(
          baseColors: <ui.Color>[ui.Color(0xFFD8E5FF), ui.Color(0xFFFFFFFF)],
          shadowGlow: ui.Color(0x66FFFFFF),
        );
    }
  }

  static TimingBarVisual timingBarSkinById(String id) {
    switch (id) {
      case 'bar_gradient':
        return const TimingBarVisual(
          style: TimingBarStyle.gradient,
          baseColors: <ui.Color>[ui.Color(0xFFB7C9FF), ui.Color(0xFFEDF2FF)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF8FD8F5),
            ui.Color(0xFFBDD0FF),
          ],
          greatColor: ui.Color(0xFFEAF6FF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x80DCE6FF),
          sheenColor: ui.Color(0xB0FFFFFF),
        );
      case 'bar_frosted':
        return const TimingBarVisual(
          style: TimingBarStyle.frostedGlass,
          baseColors: <ui.Color>[ui.Color(0x4DFFFFFF), ui.Color(0x1AFFFFFF)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xCCB8F0FF),
            ui.Color(0x99F4FBFF),
          ],
          greatColor: ui.Color(0xDDF4FBFF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x7AFFFFFF),
          sheenColor: ui.Color(0xCFFFFFFF),
        );
      case 'bar_chrome':
        return const TimingBarVisual(
          style: TimingBarStyle.chrome,
          baseColors: <ui.Color>[ui.Color(0xFF697487), ui.Color(0xFFE9EEF5)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFFB6D7EF),
            ui.Color(0xFFE6F2FA),
          ],
          greatColor: ui.Color(0xFFEAF8FF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0xA6FFFFFF),
          sheenColor: ui.Color(0xE6FFFFFF),
        );
      case 'bar_aurora':
        return const TimingBarVisual(
          style: TimingBarStyle.aurora,
          baseColors: <ui.Color>[ui.Color(0xFF143148), ui.Color(0xFF294D65)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF6DF0D1),
            ui.Color(0xFF9CB2FF),
          ],
          greatColor: ui.Color(0xB5EFFBFF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x80B8F8FF),
          sheenColor: ui.Color(0x99F3FFFF),
        );
      case 'bar_titanium':
        return const TimingBarVisual(
          style: TimingBarStyle.blackTitanium,
          baseColors: <ui.Color>[ui.Color(0xFF10141C), ui.Color(0xFF3A4352)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF63738A),
            ui.Color(0xFF8B9CB5),
          ],
          greatColor: ui.Color(0xFFD8E3F1),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x807D8799),
          sheenColor: ui.Color(0x99F0F3F8),
        );
      case 'bar_holographic':
        return const TimingBarVisual(
          style: TimingBarStyle.holographic,
          baseColors: <ui.Color>[ui.Color(0xFF84DBFF), ui.Color(0xFFFFA7EF)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF9AF8FF),
            ui.Color(0xFFFFC7F5),
          ],
          greatColor: ui.Color(0xFFF3F8FF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x99FFFFFF),
          sheenColor: ui.Color(0xF2FFFFFF),
        );
      case 'bar_galaxy':
        return const TimingBarVisual(
          style: TimingBarStyle.galaxy,
          baseColors: <ui.Color>[ui.Color(0xFF221945), ui.Color(0xFF4A2A74)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF7F8DFF),
            ui.Color(0xFFFF8BD6),
          ],
          greatColor: ui.Color(0xFFE6D9FF),
          perfectColor: ui.Color(0xFFFFFFFF),
          borderColor: ui.Color(0x80CFC3FF),
          sheenColor: ui.Color(0xDDE5D7FF),
        );
      case defaultTimingBarSkinId:
      default:
        return const TimingBarVisual(
          style: TimingBarStyle.solidMinimal,
          baseColors: <ui.Color>[ui.Color(0x40FFFFFF), ui.Color(0x26FFFFFF)],
          safeZoneColors: <ui.Color>[
            ui.Color(0xFF9FE3C8),
            ui.Color(0xFFB4BFFF),
          ],
          greatColor: ui.Color(0x99EAFBFF),
          perfectColor: ui.Color(0xDDFFFFFF),
          borderColor: ui.Color(0x44FFFFFF),
          sheenColor: ui.Color(0x8CFFFFFF),
        );
    }
  }

  static MarkerVisual markerSkinById(String id) {
    switch (id) {
      case 'marker_rounded_square':
        return const MarkerVisual(
          shape: MarkerShape.roundedSquare,
          primaryColor: ui.Color(0xFFFFFFFF),
          secondaryColor: ui.Color(0xFFCCE0FF),
          strokeColor: ui.Color(0xFFEEF5FF),
        );
      case 'marker_diamond':
        return const MarkerVisual(
          shape: MarkerShape.diamond,
          primaryColor: ui.Color(0xFFF8FCFF),
          secondaryColor: ui.Color(0xFFBCD6FF),
          strokeColor: ui.Color(0xFFF4F8FF),
        );
      case 'marker_star':
        return const MarkerVisual(
          shape: MarkerShape.star,
          primaryColor: ui.Color(0xFFFFF3C2),
          secondaryColor: ui.Color(0xFFFFD772),
          strokeColor: ui.Color(0xFFFFFAE8),
        );
      case 'marker_moon':
        return const MarkerVisual(
          shape: MarkerShape.moon,
          primaryColor: ui.Color(0xFFF8FAFF),
          secondaryColor: ui.Color(0xFFD3DBFF),
          strokeColor: ui.Color(0xFFFFFFFF),
        );
      case 'marker_crown':
        return const MarkerVisual(
          shape: MarkerShape.crown,
          primaryColor: ui.Color(0xFFFFE8A5),
          secondaryColor: ui.Color(0xFFFFC854),
          strokeColor: ui.Color(0xFFFFF5D4),
        );
      case 'marker_cat_premium':
        return const MarkerVisual(
          shape: MarkerShape.catHead,
          primaryColor: ui.Color(0xFFF7FAFF),
          secondaryColor: ui.Color(0xFFD7E0FF),
          strokeColor: ui.Color(0xFFFFFFFF),
        );
      case 'marker_cat_golden':
        return const MarkerVisual(
          shape: MarkerShape.catHead,
          primaryColor: ui.Color(0xFFFFE7A0),
          secondaryColor: ui.Color(0xFFFFB733),
          strokeColor: ui.Color(0xFFFFF2CF),
        );
      case 'marker_cat_holo':
        return const MarkerVisual(
          shape: MarkerShape.catHead,
          primaryColor: ui.Color(0xFF9EF4FF),
          secondaryColor: ui.Color(0xFFFFA4ED),
          strokeColor: ui.Color(0xFFFFFFFF),
        );
      case defaultMarkerSkinId:
      default:
        return const MarkerVisual(
          shape: MarkerShape.circle,
          primaryColor: ui.Color(0xFFFFFFFF),
          secondaryColor: ui.Color(0xFFDDE8FF),
          strokeColor: ui.Color(0xFFF8FBFF),
        );
    }
  }

  static ParticleEffectVisual particleEffectById(String id) {
    switch (id) {
      case 'fx_spark':
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFFFE8A3),
          greatGlow: ui.Color(0xFFFFF2CB),
          safeGlow: ui.Color(0xFFFFF9E3),
          failGlow: ui.Color(0xFFFF8D8D),
          intensity: 1.2,
        );
      case 'fx_trail':
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFBCEBFF),
          greatGlow: ui.Color(0xFFD9F6FF),
          safeGlow: ui.Color(0xFFEAFBFF),
          failGlow: ui.Color(0xFFFF9696),
          intensity: 1.35,
        );
      case 'fx_velvet':
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFFFD7EE),
          greatGlow: ui.Color(0xFFFFE9F6),
          safeGlow: ui.Color(0xFFFFF5FB),
          failGlow: ui.Color(0xFFFF8A9C),
          intensity: 1.22,
        );
      case 'fx_prism':
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFD3F3FF),
          greatGlow: ui.Color(0xFFFFDBF7),
          safeGlow: ui.Color(0xFFF8EEFF),
          failGlow: ui.Color(0xFFFF8BC7),
          intensity: 1.45,
        );
      case 'fx_royal_aura':
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFFFE28A),
          greatGlow: ui.Color(0xFFD5B0FF),
          safeGlow: ui.Color(0xFFF4E1FF),
          failGlow: ui.Color(0xFFFF7B9C),
          intensity: 1.65,
        );
      case defaultParticleEffectId:
      default:
        return const ParticleEffectVisual(
          perfectGlow: ui.Color(0xFFFFF3B0),
          greatGlow: ui.Color(0xFFB7FFF0),
          safeGlow: ui.Color(0xFFDFF7FF),
          failGlow: ui.Color(0xFFFF6A6A),
          intensity: 1,
        );
    }
  }

  static CosmeticLoadout loadoutFromProgress(PlayerProgress progress) {
    return CosmeticLoadout(
      towerSkin: towerSkinById(progress.selectedTowerSkin),
      timingBarSkin: timingBarSkinById(progress.selectedTimingBarSkin),
      markerSkin: markerSkinById(progress.selectedMarkerSkin),
      backgroundTheme: backgroundById(progress.selectedBackgroundTheme),
      particleEffect: particleEffectById(progress.selectedParticleEffect),
    );
  }
}

enum CosmeticCategory {
  towerSkin,
  timingBarSkin,
  markerSkin,
  backgroundTheme,
  particleEffect,
}

extension CosmeticCategoryX on CosmeticCategory {
  String get label {
    switch (this) {
      case CosmeticCategory.towerSkin:
        return 'Tower Skins';
      case CosmeticCategory.timingBarSkin:
        return 'Timing Bars';
      case CosmeticCategory.markerSkin:
        return 'Marker Skins';
      case CosmeticCategory.backgroundTheme:
        return 'Background Themes';
      case CosmeticCategory.particleEffect:
        return 'Particle Effects';
    }
  }

  String get shortLabel {
    switch (this) {
      case CosmeticCategory.towerSkin:
        return 'Tower';
      case CosmeticCategory.timingBarSkin:
        return 'Bar';
      case CosmeticCategory.markerSkin:
        return 'Marker';
      case CosmeticCategory.backgroundTheme:
        return 'Theme';
      case CosmeticCategory.particleEffect:
        return 'Particles';
    }
  }

  String get shopDescription {
    switch (this) {
      case CosmeticCategory.towerSkin:
        return 'Fresh tower finishes with no gameplay impact.';
      case CosmeticCategory.timingBarSkin:
        return 'Premium timing rails for long-term collection goals.';
      case CosmeticCategory.markerSkin:
        return 'Expressive marker silhouettes, from minimal to iconic.';
      case CosmeticCategory.backgroundTheme:
        return 'Soft gradients that set the mood of each run.';
      case CosmeticCategory.particleEffect:
        return 'Glow styles that make hits feel more luxurious.';
    }
  }
}

enum CosmeticRarity { common, rare, epic, legendary, mythic }

extension CosmeticRarityX on CosmeticRarity {
  String get label {
    switch (this) {
      case CosmeticRarity.common:
        return 'Common';
      case CosmeticRarity.rare:
        return 'Rare';
      case CosmeticRarity.epic:
        return 'Epic';
      case CosmeticRarity.legendary:
        return 'Legendary';
      case CosmeticRarity.mythic:
        return 'Mythic';
    }
  }

  Color get color {
    switch (this) {
      case CosmeticRarity.common:
        return const Color(0xFF93A0B8);
      case CosmeticRarity.rare:
        return const Color(0xFF5E8BFF);
      case CosmeticRarity.epic:
        return const Color(0xFF8E69FF);
      case CosmeticRarity.legendary:
        return const Color(0xFFFFA63D);
      case CosmeticRarity.mythic:
        return const Color(0xFFFF4FC6);
    }
  }
}

class CosmeticItem {
  const CosmeticItem({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.rarity,
    required this.cost,
    required this.accent,
    required this.secondaryAccent,
    this.featured = false,
  });

  final String id;
  final CosmeticCategory category;
  final String name;
  final String description;
  final CosmeticRarity rarity;
  final int cost;
  final Color accent;
  final Color secondaryAccent;
  final bool featured;
}

class BackgroundThemeVisual {
  const BackgroundThemeVisual({
    required this.homeGradient,
    required this.gameGradient,
  });

  final List<Color> homeGradient;
  final List<Color> gameGradient;
}

class TowerSkinVisual {
  const TowerSkinVisual({required this.baseColors, required this.shadowGlow});

  final List<ui.Color> baseColors;
  final ui.Color shadowGlow;
}

enum TimingBarStyle {
  solidMinimal,
  gradient,
  frostedGlass,
  chrome,
  aurora,
  blackTitanium,
  holographic,
  galaxy,
}

class TimingBarVisual {
  const TimingBarVisual({
    required this.style,
    required this.baseColors,
    required this.safeZoneColors,
    required this.greatColor,
    required this.perfectColor,
    required this.borderColor,
    required this.sheenColor,
  });

  final TimingBarStyle style;
  final List<ui.Color> baseColors;
  final List<ui.Color> safeZoneColors;
  final ui.Color greatColor;
  final ui.Color perfectColor;
  final ui.Color borderColor;
  final ui.Color sheenColor;
}

enum MarkerShape { circle, roundedSquare, star, diamond, moon, crown, catHead }

class MarkerVisual {
  const MarkerVisual({
    required this.shape,
    required this.primaryColor,
    required this.secondaryColor,
    required this.strokeColor,
  });

  final MarkerShape shape;
  final ui.Color primaryColor;
  final ui.Color secondaryColor;
  final ui.Color strokeColor;
}

class ParticleEffectVisual {
  const ParticleEffectVisual({
    required this.perfectGlow,
    required this.greatGlow,
    required this.safeGlow,
    required this.failGlow,
    required this.intensity,
  });

  final ui.Color perfectGlow;
  final ui.Color greatGlow;
  final ui.Color safeGlow;
  final ui.Color failGlow;
  final double intensity;
}

class CosmeticLoadout {
  const CosmeticLoadout({
    required this.towerSkin,
    required this.timingBarSkin,
    required this.markerSkin,
    required this.backgroundTheme,
    required this.particleEffect,
  });

  final TowerSkinVisual towerSkin;
  final TimingBarVisual timingBarSkin;
  final MarkerVisual markerSkin;
  final BackgroundThemeVisual backgroundTheme;
  final ParticleEffectVisual particleEffect;
}
