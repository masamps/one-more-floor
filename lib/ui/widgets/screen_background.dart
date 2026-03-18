import 'dart:ui';

import 'package:flutter/material.dart';

class ScreenBackground extends StatelessWidget {
  const ScreenBackground({
    required this.gradientColors,
    required this.child,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.topGlow = const Color(0x40FFFFFF),
    this.bottomGlow = const Color(0x26AFC6F7),
    super.key,
  });

  final List<Color> gradientColors;
  final Alignment begin;
  final Alignment end;
  final Color topGlow;
  final Color bottomGlow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: begin,
              end: end,
            ),
          ),
        ),
        IgnorePointer(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -72,
                right: -36,
                child: _GlowOrb(size: 220, color: topGlow),
              ),
              Positioned(
                left: -52,
                bottom: -88,
                child: _GlowOrb(size: 260, color: bottomGlow),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
