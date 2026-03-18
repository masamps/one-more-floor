import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../services/cosmetic_catalog.dart';
import '../hit_quality.dart';

class SafeZoneComponent extends PositionComponent {
  ui.Rect _barRect = ui.Rect.zero;
  double _startRatio = 0.35;
  double _safeWidthRatio = 0.2;
  double _greatWidthRatio = 0.12;
  double _perfectWidthRatio = 0.06;
  double _fromStartRatio = 0.35;
  double _fromSafeWidthRatio = 0.2;
  double _fromGreatWidthRatio = 0.12;
  double _fromPerfectWidthRatio = 0.06;
  double _targetStartRatio = 0.35;
  double _targetSafeWidthRatio = 0.2;
  double _targetGreatWidthRatio = 0.12;
  double _targetPerfectWidthRatio = 0.06;
  double _layoutTransitionProgress = 1;
  double _feedbackStrength = 0;
  double _visualIntensity = 0.2;
  double _revealProgress = 1;
  ui.Color _feedbackColor = const ui.Color(0x00000000);
  TimingBarVisual _barVisual = CosmeticCatalog.timingBarSkinById(
    CosmeticCatalog.defaultTimingBarSkinId,
  );
  ParticleEffectVisual _particleEffect = CosmeticCatalog.particleEffectById(
    CosmeticCatalog.defaultParticleEffectId,
  );

  void configure({
    required ui.Rect barRect,
    required TimingBarVisual barVisual,
    required double startRatio,
    required double safeWidthRatio,
    required double greatWidthRatio,
    required double perfectWidthRatio,
    required double visualIntensity,
    required ParticleEffectVisual particleEffect,
    bool preserveVisualState = false,
  }) {
    final hadBarRect = _barRect != ui.Rect.zero;
    _barRect = barRect;
    if (preserveVisualState && hadBarRect) {
      _fromStartRatio = _startRatio;
      _fromSafeWidthRatio = _safeWidthRatio;
      _fromGreatWidthRatio = _greatWidthRatio;
      _fromPerfectWidthRatio = _perfectWidthRatio;
      _targetStartRatio = startRatio;
      _targetSafeWidthRatio = safeWidthRatio;
      _targetGreatWidthRatio = greatWidthRatio;
      _targetPerfectWidthRatio = perfectWidthRatio;
      _layoutTransitionProgress = 0;
    } else {
      _startRatio = startRatio;
      _safeWidthRatio = safeWidthRatio;
      _greatWidthRatio = greatWidthRatio;
      _perfectWidthRatio = perfectWidthRatio;
      _fromStartRatio = startRatio;
      _fromSafeWidthRatio = safeWidthRatio;
      _fromGreatWidthRatio = greatWidthRatio;
      _fromPerfectWidthRatio = perfectWidthRatio;
      _targetStartRatio = startRatio;
      _targetSafeWidthRatio = safeWidthRatio;
      _targetGreatWidthRatio = greatWidthRatio;
      _targetPerfectWidthRatio = perfectWidthRatio;
      _layoutTransitionProgress = 1;
    }
    _barVisual = barVisual;
    _visualIntensity = visualIntensity;
    _particleEffect = particleEffect;
    _revealProgress = preserveVisualState && hadBarRect ? 1 : 0;
  }

  HitQuality evaluateHitQuality(double progress) {
    final safeEnd = _startRatio + _safeWidthRatio;
    if (progress < _startRatio || progress > safeEnd) {
      return HitQuality.fail;
    }

    final safeCenter = _startRatio + (_safeWidthRatio / 2);
    final distanceFromCenter = (progress - safeCenter).abs();

    if (distanceFromCenter <= _perfectWidthRatio / 2) {
      return HitQuality.perfect;
    }

    if (distanceFromCenter <= _greatWidthRatio / 2) {
      return HitQuality.great;
    }

    return HitQuality.safe;
  }

  void triggerHitFeedback(HitQuality quality) {
    switch (quality) {
      case HitQuality.perfect:
        _feedbackStrength = 1;
        _feedbackColor = _particleEffect.perfectGlow;
      case HitQuality.great:
        _feedbackStrength = 0.65;
        _feedbackColor = _particleEffect.greatGlow;
      case HitQuality.safe:
        _feedbackStrength = 0.35;
        _feedbackColor = _particleEffect.safeGlow;
      case HitQuality.fail:
        _feedbackStrength = 0.9;
        _feedbackColor = _particleEffect.failGlow;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _feedbackStrength = max(0, _feedbackStrength - dt * 2.2);
    _revealProgress = min(1, _revealProgress + dt * 3.8);
    _layoutTransitionProgress = min(1, _layoutTransitionProgress + dt * 5.2);

    final layoutT = _easeOutCubic(_layoutTransitionProgress);
    _startRatio =
        ui.lerpDouble(_fromStartRatio, _targetStartRatio, layoutT) ??
        _targetStartRatio;
    _safeWidthRatio =
        ui.lerpDouble(_fromSafeWidthRatio, _targetSafeWidthRatio, layoutT) ??
        _targetSafeWidthRatio;
    _greatWidthRatio =
        ui.lerpDouble(_fromGreatWidthRatio, _targetGreatWidthRatio, layoutT) ??
        _targetGreatWidthRatio;
    _perfectWidthRatio =
        ui.lerpDouble(
          _fromPerfectWidthRatio,
          _targetPerfectWidthRatio,
          layoutT,
        ) ??
        _targetPerfectWidthRatio;
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    if (_barRect == ui.Rect.zero) {
      return;
    }

    final reveal = _easeOutCubic(_revealProgress);
    final barInset = (1 - reveal) * 12;
    final animatedBarRect = ui.Rect.fromLTWH(
      _barRect.left,
      _barRect.top + barInset,
      _barRect.width,
      _barRect.height,
    );
    final animatedBaseRRect = ui.RRect.fromRectAndRadius(
      animatedBarRect,
      const ui.Radius.circular(18),
    );
    final safeRect = ui.Rect.fromLTWH(
      _barRect.left + _barRect.width * _startRatio,
      animatedBarRect.top,
      _barRect.width * _safeWidthRatio,
      animatedBarRect.height,
    );
    final safeRRect = ui.RRect.fromRectAndRadius(
      safeRect,
      const ui.Radius.circular(18),
    );
    final greatRect = ui.Rect.fromCenter(
      center: safeRect.center,
      width: _barRect.width * _greatWidthRatio,
      height: _barRect.height,
    );
    final perfectRect = ui.Rect.fromCenter(
      center: safeRect.center,
      width: _barRect.width * _perfectWidthRatio,
      height: _barRect.height,
    );

    canvas.drawRRect(
      animatedBaseRRect,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          animatedBarRect.topLeft,
          animatedBarRect.bottomRight,
          _barVisual.baseColors
              .map((color) => color.withValues(alpha: reveal))
              .toList(growable: false),
        ),
    );

    canvas.drawRRect(
      animatedBaseRRect,
      ui.Paint()
        ..color = _barVisual.borderColor.withValues(alpha: 0.75 * reveal)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.drawRRect(
      safeRRect,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          safeRect.topLeft,
          safeRect.bottomRight,
          _barVisual.safeZoneColors
              .map(
                (color) => ui.Color.lerp(
                  color,
                  const ui.Color(0xFFFFFFFF),
                  _visualIntensity * 0.12,
                )!.withValues(alpha: reveal),
              )
              .toList(growable: false),
        ),
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(greatRect, const ui.Radius.circular(18)),
      ui.Paint()
        ..color = _barVisual.greatColor.withValues(alpha: 0.72 * reveal),
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(perfectRect, const ui.Radius.circular(18)),
      ui.Paint()
        ..color = _barVisual.perfectColor.withValues(alpha: 0.86 * reveal),
    );

    if (_barVisual.style != TimingBarStyle.solidMinimal) {
      final sheenRect = animatedBarRect.deflate(1.4);
      final sheenPaint = ui.Paint()
        ..shader = _buildSheenShader(sheenRect, reveal)
        ..blendMode = ui.BlendMode.plus;
      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(sheenRect, const ui.Radius.circular(16)),
        sheenPaint,
      );
    }

    if (_feedbackStrength > 0) {
      canvas.drawRRect(
        animatedBaseRRect.inflate(10),
        ui.Paint()
          ..color = _feedbackColor.withValues(alpha: _feedbackStrength * 0.28)
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            18 * _particleEffect.intensity,
          ),
      );
      canvas.drawRRect(
        safeRRect.inflate(4),
        ui.Paint()
          ..color = _feedbackColor.withValues(alpha: _feedbackStrength * 0.22),
      );
    }
  }

  double _easeOutCubic(double value) {
    final inverse = 1 - value;
    return 1 - (inverse * inverse * inverse);
  }

  ui.Shader _buildSheenShader(ui.Rect rect, double reveal) {
    switch (_barVisual.style) {
      case TimingBarStyle.frostedGlass:
        return ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          <ui.Color>[
            _barVisual.sheenColor.withValues(alpha: 0.12 * reveal),
            const ui.Color(0x00FFFFFF),
            _barVisual.sheenColor.withValues(alpha: 0.18 * reveal),
          ],
          const <double>[0, 0.52, 1],
        );
      case TimingBarStyle.chrome:
        return ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          <ui.Color>[
            _barVisual.sheenColor.withValues(alpha: 0.35 * reveal),
            const ui.Color(0x00FFFFFF),
            _barVisual.sheenColor.withValues(alpha: 0.18 * reveal),
          ],
          const <double>[0, 0.36, 1],
        );
      case TimingBarStyle.aurora:
      case TimingBarStyle.holographic:
      case TimingBarStyle.galaxy:
        return ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          <ui.Color>[
            _barVisual.sheenColor.withValues(alpha: 0.22 * reveal),
            const ui.Color(0x00FFFFFF),
            _barVisual.sheenColor.withValues(alpha: 0.18 * reveal),
          ],
          const <double>[0, 0.5, 1],
        );
      case TimingBarStyle.blackTitanium:
        return ui.Gradient.linear(rect.topCenter, rect.bottomCenter, <ui.Color>[
          _barVisual.sheenColor.withValues(alpha: 0.16 * reveal),
          const ui.Color(0x00FFFFFF),
        ]);
      case TimingBarStyle.gradient:
        return ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          <ui.Color>[
            _barVisual.sheenColor.withValues(alpha: 0.16 * reveal),
            const ui.Color(0x00FFFFFF),
            _barVisual.sheenColor.withValues(alpha: 0.1 * reveal),
          ],
          const <double>[0, 0.48, 1],
        );
      case TimingBarStyle.solidMinimal:
        return ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const <ui.Color>[ui.Color(0x00FFFFFF), ui.Color(0x00FFFFFF)],
        );
    }
  }
}
