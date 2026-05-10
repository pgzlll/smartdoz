import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Ana CTA için indigo → turkuaz gradient dolgu.
class GradientFilledButton extends StatelessWidget {
  const GradientFilledButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.gradient,
    this.minimumSize = const Size(double.infinity, 56),
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Gradient? gradient;
  final Size minimumSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final g = gradient ?? AppTheme.primaryButtonGradient;
    final disabled = onPressed == null;

    final overlayForeground = disabled
        ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)
        : Colors.white;

    return IconTheme.merge(
      data: IconThemeData(color: overlayForeground),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: overlayForeground),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: disabled ? null : g,
                    color: disabled
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : null,
                  ),
                ),
              ),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: overlayForeground,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  disabledBackgroundColor: Colors.transparent,
                  disabledForegroundColor: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.38),
                  minimumSize: minimumSize,
                  padding: padding,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient [GradientFilledButton.icon] — ikon + metin.
class GradientFilledButtonIcon extends StatelessWidget {
  const GradientFilledButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.gradient,
    this.minimumSize = const Size(double.infinity, 52),
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final Widget label;
  final Gradient? gradient;
  final Size minimumSize;

  @override
  Widget build(BuildContext context) {
    return GradientFilledButton(
      onPressed: onPressed,
      gradient: gradient,
      minimumSize: minimumSize,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 10),
          label,
        ],
      ),
    );
  }
}
