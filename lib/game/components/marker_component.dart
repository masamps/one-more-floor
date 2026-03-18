import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';

import '../../services/cosmetic_catalog.dart';
import '../hit_quality.dart';

class MarkerComponent extends PositionComponent {
  ui.Rect _barRect = ui.Rect.zero;
  double _progress = 0;
  double _speed = 1.2;
  double _targetSpeed = 1.2;
  double _travel = 0.08;
  double _shakeTime = 0;
  double _bounceStrength = 0;
  double _revealProgress = 1;
  ui.Color _glowColor = const ui.Color(0x55FFFFFF);
  MarkerVisual _markerVisual = CosmeticCatalog.markerSkinById(
    CosmeticCatalog.defaultMarkerSkinId,
  );
  ParticleEffectVisual _particleEffect = CosmeticCatalog.particleEffectById(
    CosmeticCatalog.defaultParticleEffectId,
  );

  bool isMoving = false;

  double get progress => _progress;

  void configure({
    required ui.Rect barRect,
    required double speed,
    required MarkerVisual markerVisual,
    required ParticleEffectVisual particleEffect,
    double initialProgress = 0.08,
    bool preserveMomentum = false,
  }) {
    final hadBarRect = _barRect != ui.Rect.zero;
    _barRect = barRect;
    _targetSpeed = speed;
    _markerVisual = markerVisual;
    _particleEffect = particleEffect;

    if (preserveMomentum && hadBarRect) {
      _shakeTime = 0;
      _bounceStrength = max(_bounceStrength, 0.14);
      _revealProgress = 1;
      isMoving = true;
      return;
    }

    _progress = initialProgress.clamp(0.0, 1.0);
    _travel = _progress;
    _speed = speed;
    _shakeTime = 0;
    _bounceStrength = 0;
    _revealProgress = 0;
    _glowColor = particleEffect.safeGlow.withValues(alpha: 0.33);
    isMoving = true;
  }

  void stop() {
    isMoving = false;
  }

  void triggerFailure() {
    _shakeTime = 0.22;
    _glowColor = _particleEffect.failGlow.withValues(alpha: 0.53);
    _bounceStrength = 0.18;
  }

  void triggerHitFeedback(HitQuality quality) {
    switch (quality) {
      case HitQuality.perfect:
        _bounceStrength = 1;
        _glowColor = _particleEffect.perfectGlow.withValues(alpha: 0.66);
      case HitQuality.great:
        _bounceStrength = 0.55;
        _glowColor = _particleEffect.greatGlow.withValues(alpha: 0.53);
      case HitQuality.safe:
        _bounceStrength = 0.25;
        _glowColor = _particleEffect.safeGlow.withValues(alpha: 0.33);
      case HitQuality.fail:
        triggerFailure();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _speed =
        ui.lerpDouble(_speed, _targetSpeed, min(1, dt * 5.5)) ?? _targetSpeed;

    if (isMoving) {
      _travel += _speed * dt;
      _progress = _pingPong(_travel);
    }

    _shakeTime = max(0, _shakeTime - dt);
    _bounceStrength = max(0, _bounceStrength - dt * 2.6);
    _revealProgress = min(1, _revealProgress + dt * 4.2);
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    if (_barRect == ui.Rect.zero) {
      return;
    }

    final centerX = _barRect.left + (_barRect.width * _progress);
    final jitter = _shakeTime > 0 ? sin(_shakeTime * 90) * 6 : 0.0;
    final bounceScale =
        1 + sin((1 - _bounceStrength) * pi) * _bounceStrength * 0.18;
    final revealScale = 0.94 + (_easeOutCubic(_revealProgress) * 0.06);
    final markerRect = ui.Rect.fromCenter(
      center: ui.Offset(centerX + jitter, _barRect.center.dy),
      width: 26 * (1 + _bounceStrength * 0.12) * revealScale,
      height: (_barRect.height + 18) * bounceScale * revealScale,
    );
    final revealAlpha = _easeOutCubic(_revealProgress);

    _drawMarkerShape(canvas, markerRect, revealAlpha);

    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(
        markerRect.inflate(8),
        const ui.Radius.circular(16),
      ),
      ui.Paint()
        ..color = _glowColor.withValues(
          alpha:
              (0.18 + _bounceStrength * 0.25) *
              revealAlpha *
              _particleEffect.intensity,
        )
        ..maskFilter = ui.MaskFilter.blur(
          ui.BlurStyle.normal,
          14 * _particleEffect.intensity,
        ),
    );
  }

  void _drawMarkerShape(ui.Canvas canvas, ui.Rect rect, double alpha) {
    final fillPaint = ui.Paint()
      ..shader =
          ui.Gradient.linear(rect.topCenter, rect.bottomCenter, <ui.Color>[
            _markerVisual.primaryColor.withValues(alpha: alpha),
            _markerVisual.secondaryColor.withValues(alpha: alpha),
          ]);
    final strokePaint = ui.Paint()
      ..color = _markerVisual.strokeColor.withValues(alpha: alpha * 0.88)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1.4;

    switch (_markerVisual.shape) {
      case MarkerShape.circle:
        canvas.drawOval(rect, fillPaint);
        canvas.drawOval(rect.deflate(0.8), strokePaint);
      case MarkerShape.roundedSquare:
        final rrect = ui.RRect.fromRectAndRadius(
          rect,
          const ui.Radius.circular(11),
        );
        canvas.drawRRect(rrect, fillPaint);
        canvas.drawRRect(rrect.deflate(0.8), strokePaint);
      case MarkerShape.diamond:
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.rotate(pi / 4);
        final diamondRect = ui.Rect.fromCenter(
          center: ui.Offset.zero,
          width: rect.width * 0.68,
          height: rect.width * 0.68,
        );
        final diamond = ui.RRect.fromRectAndRadius(
          diamondRect,
          const ui.Radius.circular(7),
        );
        canvas.drawRRect(diamond, fillPaint);
        canvas.drawRRect(diamond.deflate(0.8), strokePaint);
        canvas.restore();
      case MarkerShape.star:
        final star = _createStarPath(rect);
        canvas.drawPath(star, fillPaint);
        canvas.drawPath(star, strokePaint);
      case MarkerShape.moon:
        final outer = ui.Path()..addOval(rect);
        final inner = ui.Path()
          ..addOval(
            rect
                .shift(ui.Offset(rect.width * 0.2, 0))
                .deflate(rect.width * 0.1),
          );
        final moon = ui.Path.combine(ui.PathOperation.difference, outer, inner);
        canvas.drawPath(moon, fillPaint);
        canvas.drawPath(moon, strokePaint);
      case MarkerShape.crown:
        final crown = _createCrownPath(rect);
        canvas.drawPath(crown, fillPaint);
        canvas.drawPath(crown, strokePaint);
      case MarkerShape.catHead:
        final cat = _createCatPath(rect);
        canvas.drawPath(cat, fillPaint);
        canvas.drawPath(cat, strokePaint);
    }
  }

  ui.Path _createStarPath(ui.Rect rect) {
    final center = rect.center;
    final outerRadius = rect.width * 0.34;
    final innerRadius = outerRadius * 0.46;
    final path = ui.Path();

    for (var index = 0; index < 10; index++) {
      final angle = (-pi / 2) + (index * pi / 5);
      final radius = index.isEven ? outerRadius : innerRadius;
      final point = ui.Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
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

  ui.Path _createCrownPath(ui.Rect rect) {
    final path = ui.Path()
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
    return path;
  }

  ui.Path _createCatPath(ui.Rect rect) {
    final left = rect.left;
    final top = rect.top;
    final width = rect.width;
    final height = rect.height;

    return ui.Path()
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

  double _pingPong(double value) {
    final cycle = value % 2;
    return cycle <= 1 ? cycle : 2 - cycle;
  }

  double _easeOutCubic(double value) {
    final inverse = 1 - value;
    return 1 - (inverse * inverse * inverse);
  }
}
