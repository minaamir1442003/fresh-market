import 'package:flutter/material.dart';

/// Image.asset with a graceful gradient + icon fallback, so the app looks
/// finished even before the real artwork is dropped into /assets.
class AssetImageBox extends StatelessWidget {
  const AssetImageBox({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_rounded,
    this.fallbackColor = const Color(0xFFE6007E),
    this.fallbackTint = const Color(0xFFFFE6F2),
    this.iconSize = 36,
    this.alignment = Alignment.center,
  });
  final String path;
  final BoxFit fit;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final Color fallbackTint;
  final double iconSize;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, __, ___) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [fallbackTint, Colors.white],
          ),
        ),
        child: Center(
          child: Icon(fallbackIcon, size: iconSize, color: fallbackColor.withValues(alpha: .55)),
        ),
      ),
    );
  }
}
