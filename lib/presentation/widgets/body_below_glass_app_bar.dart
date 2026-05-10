import 'package:flutter/material.dart';

/// [extendBodyBehindAppBar] kullanıldığında içeriği durum çubuğu + AppBar yüksekliği kadar aşağı kaydırır.
class BodyBelowGlassAppBar extends StatelessWidget {
  const BodyBelowGlassAppBar({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: child,
    );
  }
}
