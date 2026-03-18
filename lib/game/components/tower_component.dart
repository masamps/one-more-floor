import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../services/cosmetic_catalog.dart';

class TowerComponent extends PositionComponent {
  ui.Rect _bounds = ui.Rect.zero;
  int _floor = 1;
  double _successPulse = 0;
  double _shakeTime = 0;
  double _visualIntensity = 0.2;
  double _climbProgress = 1;
  double _climbDistance = 0;
  double _introProgress = 1;
  double _flashStrength = 0;
  ui.Color _flashColor = const ui.Color(0x00000000);
  TowerSkinVisual _skin = CosmeticCatalog.towerSkinById(
    CosmeticCatalog.defaultTowerSkinId,
  );
  ParticleEffectVisual _particleEffect = CosmeticCatalog.particleEffectById(
    CosmeticCatalog.defaultParticleEffectId,
  );

  void configure({
    required ui.Rect bounds,
    required int floor,
    required double visualIntensity,
    required TowerSkinVisual skin,
    required ParticleEffectVisual particleEffect,
  }) {
    if (floor != _floor) {
      _climbProgress = 0;
      _climbDistance =
          ui.lerpDouble(14, 24, ((floor - 1) / 10).clamp(0.0, 1.0)) ?? 18;
    }

    if (_bounds == ui.Rect.zero) {
      _introProgress = 0;
    }

    _bounds = bounds;
    _floor = floor;
    _visualIntensity = visualIntensity;
    _skin = skin;
    _particleEffect = particleEffect;
  }

  void triggerSuccessPulse([double strength = 1]) {
    _successPulse = strength;
    _flashStrength = max(_flashStrength, strength * 0.32);
    _flashColor = _particleEffect.greatGlow.withValues(alpha: 0.52);
  }

  void triggerFailureShake() {
    _shakeTime = 0.22;
    _flashStrength = 0.45;
    _flashColor = const ui.Color(0x88FF6B6B);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _successPulse = max(0, _successPulse - dt * 1.6);
    _shakeTime = max(0, _shakeTime - dt);
    _flashStrength = max(0, _flashStrength - dt * 2.4);
    _introProgress = min(1, _introProgress + dt * 2.8);
    _climbProgress = min(1, _climbProgress + dt * 2.5);
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    if (_bounds == ui.Rect.zero) {
      return;
    }

    final gradientRect = ui.Rect.fromLTWH(0, 0, _bounds.right, _bounds.bottom);
    canvas.drawRect(
      gradientRect,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          gradientRect.topCenter,
          gradientRect.bottomCenter,
          const <ui.Color>[
            ui.Color(0xFF122036),
            ui.Color(0xFF223A67),
            ui.Color(0xFF496C9A),
          ],
          const <double>[0, 0.45, 1],
        ),
    );

    final shakeOffset = _shakeTime > 0 ? sin(_shakeTime * 90) * 10 : 0.0;
    final intro = _easeOutCubic(_introProgress);
    final climb = _easeOutCubic(_climbProgress);
    final sceneOffsetY = (1 - intro) * 24 - (1 - climb) * _climbDistance;
    final towerGrowth = ((_floor - 1) / 10).clamp(0.0, 1.0);
    final visibleFloors = min(6, max(1, _floor));

    // Keep the tower visually humble in the first moments so growth reads as
    // earned progress instead of starting as a fully built structure.
    final baseWidthFactor = ui.lerpDouble(0.18, 0.36, towerGrowth) ?? 0.24;
    final widthStep = ui.lerpDouble(0.024, 0.048, towerGrowth) ?? 0.03;
    final floorHeight = ui.lerpDouble(16, 24, towerGrowth) ?? 20;
    final floorSpacing = ui.lerpDouble(28, 44, towerGrowth) ?? 34;
    final bottomInset = ui.lerpDouble(34, 62, towerGrowth) ?? 42;

    canvas.save();
    canvas.translate(shakeOffset, sceneOffsetY);

    final pedestalRect = ui.Rect.fromCenter(
      center: ui.Offset(
        _bounds.center.dx,
        _bounds.bottom - bottomInset + floorSpacing * 0.68,
      ),
      width: _bounds.width * (baseWidthFactor + widthStep * 1.35),
      height: 10,
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(pedestalRect, const ui.Radius.circular(999)),
      ui.Paint()..color = const ui.Color(0x18FFFFFF),
    );

    for (var index = 0; index < visibleFloors; index++) {
      final depth = visibleFloors - index - 1;
      final width = _bounds.width * (baseWidthFactor + depth * widthStep);
      final height = floorHeight;
      final left = _bounds.center.dx - (width / 2);
      final top = _bounds.bottom - (index * floorSpacing) - bottomInset;
      final rect = ui.Rect.fromLTWH(left, top, width, height);
      final elevationGlow = _successPulse * (1 - index / visibleFloors) * 0.7;

      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(rect, const ui.Radius.circular(16)),
        ui.Paint()
          ..shader =
              ui.Gradient.linear(rect.topLeft, rect.bottomRight, <ui.Color>[
                ui.Color.lerp(
                      _skin.baseColors.first,
                      const ui.Color(0xFFC4FFD8),
                      _visualIntensity * 0.35,
                    ) ??
                    _skin.baseColors.first,
                _skin.baseColors.last,
              ]),
      );

      if (elevationGlow > 0) {
        canvas.drawRRect(
          ui.RRect.fromRectAndRadius(
            rect.inflate(10),
            const ui.Radius.circular(22),
          ),
          ui.Paint()
            ..color = _skin.shadowGlow.withValues(
              alpha: elevationGlow * 0.4 * _particleEffect.intensity,
            )
            ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 14),
        );
      }
    }

    canvas.restore();

    if (_flashStrength > 0) {
      canvas.drawRect(
        gradientRect,
        ui.Paint()
          ..color = _flashColor.withValues(alpha: _flashStrength * 0.14)
          ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 18),
      );
    }
  }

  double _easeOutCubic(double value) {
    final inverse = 1 - value;
    return 1 - (inverse * inverse * inverse);
  }
}
