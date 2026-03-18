import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../services/cosmetic_catalog.dart';
import '../../services/save_service.dart';
import '../widgets/coin_display.dart';
import '../widgets/premium_panel.dart';
import '../widgets/screen_background.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({required this.saveService, super.key});

  final SaveService saveService;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const List<CosmeticCategory> _categories = <CosmeticCategory>[
    CosmeticCategory.markerSkin,
    CosmeticCategory.timingBarSkin,
    CosmeticCategory.backgroundTheme,
    CosmeticCategory.particleEffect,
    CosmeticCategory.towerSkin,
  ];

  late PlayerProgress _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.saveService.loadProgress();
  }

  Future<void> _buyItem(CosmeticItem item) async {
    if (_progress.owns(item.id) || _progress.totalCoins < item.cost) {
      return;
    }

    await widget.saveService.unlockCosmetic(item.id, cost: item.cost);
    await _equipItem(item);
    _refreshProgress();
  }

  Future<void> _selectItem(CosmeticItem item) async {
    if (!_progress.owns(item.id)) {
      return;
    }

    await _equipItem(item);
    _refreshProgress();
  }

  Future<void> _equipItem(CosmeticItem item) async {
    switch (item.category) {
      case CosmeticCategory.towerSkin:
        await widget.saveService.selectCosmetic(towerSkin: item.id);
      case CosmeticCategory.timingBarSkin:
        await widget.saveService.selectCosmetic(timingBarSkin: item.id);
      case CosmeticCategory.markerSkin:
        await widget.saveService.selectCosmetic(markerSkin: item.id);
      case CosmeticCategory.backgroundTheme:
        await widget.saveService.selectCosmetic(backgroundTheme: item.id);
      case CosmeticCategory.particleEffect:
        await widget.saveService.selectCosmetic(particleEffect: item.id);
    }
  }

  void _refreshProgress() {
    setState(() {
      _progress = widget.saveService.loadProgress();
    });
  }

  bool _isSelected(CosmeticItem item) {
    switch (item.category) {
      case CosmeticCategory.towerSkin:
        return _progress.selectedTowerSkin == item.id;
      case CosmeticCategory.timingBarSkin:
        return _progress.selectedTimingBarSkin == item.id;
      case CosmeticCategory.markerSkin:
        return _progress.selectedMarkerSkin == item.id;
      case CosmeticCategory.backgroundTheme:
        return _progress.selectedBackgroundTheme == item.id;
      case CosmeticCategory.particleEffect:
        return _progress.selectedParticleEffect == item.id;
    }
  }

  String _formatCoins(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      final fromEnd = digits.length - index;
      buffer.write(digits[index]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundVisual = CosmeticCatalog.backgroundById(
      _progress.selectedBackgroundTheme,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      extendBodyBehindAppBar: true,
      body: ScreenBackground(
        gradientColors: backgroundVisual.homeGradient,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 104, 20, 28),
          children: <Widget>[
            PremiumPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Build a look worth chasing.',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 0.98,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Every item is cosmetic-only. Buy, own, and equip premium looks without changing gameplay.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF5C6A84)),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(child: CoinDisplay(coins: _progress.totalCoins)),
                      const SizedBox(width: 12),
                      const _ShopMetaPill(
                        title: 'Rarity',
                        value: 'Common to Mythic',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _FeaturedShelf(
              items: CosmeticCatalog.featuredItems,
              progress: _progress,
              isSelected: _isSelected,
              onBuy: _buyItem,
              onSelect: _selectItem,
              formatCoins: _formatCoins,
            ),
            const SizedBox(height: 16),
            for (
              var index = 0;
              index < _categories.length;
              index++
            ) ...<Widget>[
              _ShopSection(
                category: _categories[index],
                items: _itemsForCategory(_categories[index]),
                progress: _progress,
                isSelected: _isSelected,
                onBuy: _buyItem,
                onSelect: _selectItem,
                formatCoins: _formatCoins,
              ),
              if (index < _categories.length - 1) const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  List<CosmeticItem> _itemsForCategory(CosmeticCategory category) {
    switch (category) {
      case CosmeticCategory.towerSkin:
        return CosmeticCatalog.towerSkins;
      case CosmeticCategory.timingBarSkin:
        return CosmeticCatalog.timingBarSkins;
      case CosmeticCategory.markerSkin:
        return CosmeticCatalog.markerSkins;
      case CosmeticCategory.backgroundTheme:
        return CosmeticCatalog.backgroundThemes;
      case CosmeticCategory.particleEffect:
        return CosmeticCatalog.particleEffects;
    }
  }
}

class _ShopMetaPill extends StatelessWidget {
  const _ShopMetaPill({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.68)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7A879E),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF20304D),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedShelf extends StatelessWidget {
  const _FeaturedShelf({
    required this.items,
    required this.progress,
    required this.isSelected,
    required this.onBuy,
    required this.onSelect,
    required this.formatCoins,
  });

  final List<CosmeticItem> items;
  final PlayerProgress progress;
  final bool Function(CosmeticItem item) isSelected;
  final Future<void> Function(CosmeticItem item) onBuy;
  final Future<void> Function(CosmeticItem item) onSelect;
  final String Function(int value) formatCoins;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Vault Picks',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Aspirational cosmetics designed to anchor long-term collection goals.',
            style: TextStyle(fontSize: 13, color: Color(0xFF6D7990)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 274,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return SizedBox(
                  width: 238,
                  child: _ShopCard(
                    item: item,
                    owned: progress.owns(item.id),
                    selected: isSelected(item),
                    affordable: progress.totalCoins >= item.cost,
                    showCategoryLabel: true,
                    formatCoins: formatCoins,
                    onBuy: () => onBuy(item),
                    onSelect: () => onSelect(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopSection extends StatelessWidget {
  const _ShopSection({
    required this.category,
    required this.items,
    required this.progress,
    required this.isSelected,
    required this.onBuy,
    required this.onSelect,
    required this.formatCoins,
  });

  final CosmeticCategory category;
  final List<CosmeticItem> items;
  final PlayerProgress progress;
  final bool Function(CosmeticItem item) isSelected;
  final Future<void> Function(CosmeticItem item) onBuy;
  final Future<void> Function(CosmeticItem item) onSelect;
  final String Function(int value) formatCoins;

  @override
  Widget build(BuildContext context) {
    return PremiumPanel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            category.label,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            category.shopDescription,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6D7990)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 266,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return SizedBox(
                  width: 228,
                  child: _ShopCard(
                    item: item,
                    owned: progress.owns(item.id),
                    selected: isSelected(item),
                    affordable: progress.totalCoins >= item.cost,
                    formatCoins: formatCoins,
                    onBuy: () => onBuy(item),
                    onSelect: () => onSelect(item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.item,
    required this.owned,
    required this.selected,
    required this.affordable,
    required this.formatCoins,
    required this.onBuy,
    required this.onSelect,
    this.showCategoryLabel = false,
  });

  final CosmeticItem item;
  final bool owned;
  final bool selected;
  final bool affordable;
  final bool showCategoryLabel;
  final String Function(int value) formatCoins;
  final VoidCallback onBuy;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final actionLabel = switch ((owned, selected)) {
      (false, _) => 'Buy',
      (true, true) => 'Equipped',
      (true, false) => 'Equip',
    };
    final actionEnabled = !selected && (owned || affordable);
    final statusLabel = selected
        ? 'Equipped'
        : owned
        ? 'Owned'
        : '${formatCoins(item.cost)} coins';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: <Color>[
            item.secondaryAccent.withValues(alpha: 0.98),
            item.accent.withValues(alpha: 0.22),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: selected
              ? item.rarity.color.withValues(alpha: 0.76)
              : item.accent.withValues(alpha: 0.28),
          width: selected ? 1.4 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: item.accent.withValues(alpha: selected ? 0.18 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _RarityPill(rarity: item.rarity),
              if (showCategoryLabel) ...<Widget>[
                const SizedBox(width: 8),
                _CategoryPill(label: item.category.shortLabel),
              ],
              const Spacer(),
              if (owned)
                Text(
                  selected ? 'Equipped' : 'Owned',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5C6A84),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(child: _CosmeticPreview(item: item)),
          const SizedBox(height: 14),
          Text(
            item.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF5C6A84),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: owned
                        ? const Color(0xFF4F5F7A)
                        : affordable
                        ? const Color(0xFF25344E)
                        : const Color(0xFF8C95A6),
                  ),
                ),
              ),
              TextButton(
                onPressed: actionEnabled ? (owned ? onSelect : onBuy) : null,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  backgroundColor: selected
                      ? const Color(0x221F2E45)
                      : (owned || affordable)
                      ? item.accent.withValues(alpha: 0.22)
                      : const Color(0x121F2E45),
                  foregroundColor: selected
                      ? const Color(0xFF31415C)
                      : const Color(0xFF1B2436),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  side: BorderSide(color: item.accent.withValues(alpha: 0.18)),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RarityPill extends StatelessWidget {
  const _RarityPill({required this.rarity});

  final CosmeticRarity rarity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: rarity.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: rarity.color.withValues(alpha: 0.18)),
      ),
      child: Text(
        rarity.label,
        style: TextStyle(
          fontSize: 11,
          color: rarity.color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.48)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF4F5F7A),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CosmeticPreview extends StatelessWidget {
  const _CosmeticPreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.36),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.52)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
          color: Colors.white.withValues(alpha: 0.22),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: switch (item.category) {
                CosmeticCategory.towerSkin => _TowerPreview(item: item),
                CosmeticCategory.timingBarSkin => _TimingBarPreview(item: item),
                CosmeticCategory.markerSkin => _MarkerPreview(item: item),
                CosmeticCategory.backgroundTheme => _BackgroundPreview(
                  item: item,
                ),
                CosmeticCategory.particleEffect => _ParticlePreview(item: item),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TowerPreview extends StatelessWidget {
  const _TowerPreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final skin = CosmeticCatalog.towerSkinById(item.id);
    return SizedBox(
      width: double.infinity,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 120,
          height: 88,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: <Widget>[
              _TowerSlab(width: 88, height: 14, colors: skin.baseColors),
              Positioned(
                bottom: 20,
                child: _TowerSlab(
                  width: 72,
                  height: 14,
                  colors: skin.baseColors,
                ),
              ),
              Positioned(
                bottom: 40,
                child: _TowerSlab(
                  width: 56,
                  height: 14,
                  colors: skin.baseColors,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TowerSlab extends StatelessWidget {
  const _TowerSlab({
    required this.width,
    required this.height,
    required this.colors,
  });

  final double width;
  final double height;
  final List<ui.Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: LinearGradient(
          colors: colors.cast<Color>(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _TimingBarPreview extends StatelessWidget {
  const _TimingBarPreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final visual = CosmeticCatalog.timingBarSkinById(item.id);
    return CustomPaint(
      size: const Size(154, 74),
      painter: _TimingBarPreviewPainter(visual),
    );
  }
}

class _TimingBarPreviewPainter extends CustomPainter {
  const _TimingBarPreviewPainter(this.visual);

  final TimingBarVisual visual;

  @override
  void paint(Canvas canvas, Size size) {
    final barRect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.9,
      height: 24,
    );
    final safeRect = Rect.fromCenter(
      center: barRect.center,
      width: barRect.width * 0.28,
      height: barRect.height,
    );
    final greatRect = Rect.fromCenter(
      center: safeRect.center,
      width: safeRect.width * 0.58,
      height: safeRect.height,
    );
    final perfectRect = Rect.fromCenter(
      center: safeRect.center,
      width: safeRect.width * 0.28,
      height: safeRect.height,
    );

    final barRRect = RRect.fromRectAndRadius(
      barRect,
      const Radius.circular(18),
    );
    canvas.drawRRect(
      barRRect,
      Paint()
        ..shader = ui.Gradient.linear(
          barRect.topLeft,
          barRect.bottomRight,
          visual.baseColors,
        ),
    );
    canvas.drawRRect(
      barRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = visual.borderColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(safeRect, const Radius.circular(18)),
      Paint()
        ..shader = ui.Gradient.linear(
          safeRect.topLeft,
          safeRect.bottomRight,
          visual.safeZoneColors,
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(greatRect, const Radius.circular(18)),
      Paint()..color = visual.greatColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(perfectRect, const Radius.circular(18)),
      Paint()..color = visual.perfectColor,
    );
  }

  @override
  bool shouldRepaint(covariant _TimingBarPreviewPainter oldDelegate) {
    return oldDelegate.visual != visual;
  }
}

class _MarkerPreview extends StatelessWidget {
  const _MarkerPreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final visual = CosmeticCatalog.markerSkinById(item.id);
    return CustomPaint(
      size: const Size(88, 88),
      painter: _MarkerPreviewPainter(visual),
    );
  }
}

class _MarkerPreviewPainter extends CustomPainter {
  const _MarkerPreviewPainter(this.visual);

  final MarkerVisual visual;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 54,
      height: 54,
    );
    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, <Color>[
        visual.primaryColor,
        visual.secondaryColor,
      ]);
    final strokePaint = Paint()
      ..color = visual.strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    switch (visual.shape) {
      case MarkerShape.circle:
        canvas.drawOval(rect, fillPaint);
        canvas.drawOval(rect.deflate(1), strokePaint);
      case MarkerShape.roundedSquare:
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(14));
        canvas.drawRRect(rrect, fillPaint);
        canvas.drawRRect(rrect.deflate(1), strokePaint);
      case MarkerShape.diamond:
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.rotate(math.pi / 4);
        final diamondRect = Rect.fromCenter(
          center: Offset.zero,
          width: rect.width * 0.72,
          height: rect.width * 0.72,
        );
        final diamond = RRect.fromRectAndRadius(
          diamondRect,
          const Radius.circular(9),
        );
        canvas.drawRRect(diamond, fillPaint);
        canvas.drawRRect(diamond.deflate(1), strokePaint);
        canvas.restore();
      case MarkerShape.star:
        final star = _starPath(rect);
        canvas.drawPath(star, fillPaint);
        canvas.drawPath(star, strokePaint);
      case MarkerShape.moon:
        final outer = Path()..addOval(rect);
        final inner = Path()
          ..addOval(
            rect.shift(Offset(rect.width * 0.2, 0)).deflate(rect.width * 0.12),
          );
        final moon = Path.combine(PathOperation.difference, outer, inner);
        canvas.drawPath(moon, fillPaint);
        canvas.drawPath(moon, strokePaint);
      case MarkerShape.crown:
        final crown = _crownPath(rect);
        canvas.drawPath(crown, fillPaint);
        canvas.drawPath(crown, strokePaint);
      case MarkerShape.catHead:
        final cat = _catPath(rect);
        canvas.drawPath(cat, fillPaint);
        canvas.drawPath(cat, strokePaint);
    }
  }

  Path _starPath(Rect rect) {
    final center = rect.center;
    final outerRadius = rect.width * 0.34;
    final innerRadius = outerRadius * 0.46;
    final path = Path();

    for (var index = 0; index < 10; index++) {
      final angle = (-math.pi / 2) + (index * math.pi / 5);
      final radius = index.isEven ? outerRadius : innerRadius;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    path.close();
    return path;
  }

  Path _crownPath(Rect rect) {
    return Path()
      ..moveTo(rect.left + rect.width * 0.16, rect.bottom - rect.height * 0.2)
      ..lineTo(rect.left + rect.width * 0.28, rect.top + rect.height * 0.28)
      ..lineTo(rect.center.dx, rect.top + rect.height * 0.46)
      ..lineTo(rect.left + rect.width * 0.72, rect.top + rect.height * 0.28)
      ..lineTo(rect.left + rect.width * 0.84, rect.bottom - rect.height * 0.2)
      ..lineTo(rect.right - rect.width * 0.12, rect.bottom - rect.height * 0.2)
      ..lineTo(rect.right - rect.width * 0.18, rect.bottom - rect.height * 0.06)
      ..lineTo(rect.left + rect.width * 0.18, rect.bottom - rect.height * 0.06)
      ..lineTo(rect.left + rect.width * 0.12, rect.bottom - rect.height * 0.2)
      ..close();
  }

  Path _catPath(Rect rect) {
    final left = rect.left;
    final top = rect.top;
    final width = rect.width;
    final height = rect.height;

    return Path()
      ..moveTo(left + width * 0.28, top + height * 0.34)
      ..lineTo(left + width * 0.18, top + height * 0.1)
      ..quadraticBezierTo(
        left + width * 0.16,
        top + height * 0.02,
        left + width * 0.28,
        top + height * 0.1,
      )
      ..lineTo(left + width * 0.38, top + height * 0.22)
      ..quadraticBezierTo(
        rect.center.dx,
        top + height * 0.02,
        left + width * 0.62,
        top + height * 0.22,
      )
      ..lineTo(left + width * 0.72, top + height * 0.1)
      ..quadraticBezierTo(
        left + width * 0.84,
        top + height * 0.02,
        left + width * 0.82,
        top + height * 0.1,
      )
      ..lineTo(left + width * 0.72, top + height * 0.34)
      ..quadraticBezierTo(
        left + width * 0.86,
        top + height * 0.45,
        left + width * 0.8,
        top + height * 0.72,
      )
      ..quadraticBezierTo(
        rect.center.dx,
        rect.bottom - height * 0.02,
        left + width * 0.2,
        top + height * 0.72,
      )
      ..quadraticBezierTo(
        left + width * 0.14,
        top + height * 0.45,
        left + width * 0.28,
        top + height * 0.34,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _MarkerPreviewPainter oldDelegate) {
    return oldDelegate.visual != visual;
  }
}

class _BackgroundPreview extends StatelessWidget {
  const _BackgroundPreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final visual = CosmeticCatalog.backgroundById(item.id);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: visual.gameGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 14,
            right: 18,
            child: _GlowOrb(color: item.secondaryAccent, size: 26),
          ),
          Positioned(
            bottom: 18,
            left: 20,
            child: _GlowOrb(color: item.accent, size: 34),
          ),
        ],
      ),
    );
  }
}

class _ParticlePreview extends StatelessWidget {
  const _ParticlePreview({required this.item});

  final CosmeticItem item;

  @override
  Widget build(BuildContext context) {
    final visual = CosmeticCatalog.particleEffectById(item.id);
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _GlowOrb(color: visual.safeGlow, size: 26),
          Positioned(
            left: 40,
            top: 14,
            child: _GlowOrb(color: visual.perfectGlow, size: 18),
          ),
          Positioned(
            right: 42,
            bottom: 20,
            child: _GlowOrb(color: visual.greatGlow, size: 22),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.32),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: 0.42),
            blurRadius: size,
            spreadRadius: size * 0.08,
          ),
        ],
      ),
    );
  }
}
