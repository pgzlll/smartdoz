import 'dart:ui';

import 'package:flutter/material.dart';

/// Hafif buzlu cam (blur) + yarı saydam yüzey ile modern üst çubuk.
class SmartDozAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SmartDozAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle,
    this.leading,
    this.automaticallyImplyLeading = true,
  });

  final Widget title;
  final List<Widget>? actions;
  final bool? centerTitle;
  final Widget? leading;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.72),
              border: Border(
                bottom: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ),
      ),
      title: title,
      actions: actions,
      centerTitle: centerTitle ?? false,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      iconTheme: IconThemeData(color: scheme.onSurface),
      titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle,
    );
  }
}
