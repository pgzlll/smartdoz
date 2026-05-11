import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

class BlurredMovingOrbs extends StatefulWidget {
  const BlurredMovingOrbs({super.key});

  @override
  State<BlurredMovingOrbs> createState() => _BlurredMovingOrbsState();
}

class _BlurredMovingOrbsState extends State<BlurredMovingOrbs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * math.pi * 2;
        final dx1 = math.sin(t) * 24;
        final dy1 = math.cos(t * 0.9) * 18;
        final dx2 = math.cos(t * 0.85) * 18;
        final dy2 = math.sin(t * 1.1) * 22;
        final dx3 = math.sin(t * 1.2) * 20;
        final dy3 = math.cos(t * 0.7) * 16;

        return Stack(
          children: [
            Positioned(
              left: -30 + dx1,
              top: 90 + dy1,
              child: _Orb(
                size: 160,
                color: scheme.primary.withValues(alpha: 0.18),
              ),
            ),
            Positioned(
              right: -36 + dx2,
              top: 210 + dy2,
              child: _Orb(
                size: 180,
                color: scheme.secondary.withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              left: 120 + dx3,
              bottom: -44 + dy3,
              child: _Orb(
                size: 200,
                color: scheme.tertiary.withValues(alpha: 0.12),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}
