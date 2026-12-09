import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/ext.dart';
import 'common.dart';

/// Translucent square icon button used on the magenta headers.
class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.icon, this.onTap, this.size = 44, this.badge, this.solid = false});
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Widget? badge;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: solid ? Colors.white : Colors.white.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(size / 3),
                border: Border.all(color: Colors.white.withValues(alpha: .22)),
              ),
              child: Icon(icon, color: solid ? AppColors.primary : Colors.white, size: size * .5),
            ),
            if (badge != null) PositionedDirectional(top: -5, start: -5, child: badge!),
          ],
        ),
      ),
    );
  }
}

/// Curved magenta header shared by most screens.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = true,
    this.bottom,
    this.onBack,
    this.leading,
    this.radius = 32,
    this.gradient = AppColors.headerGradient,
    this.titleWidget,
  });
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final Widget? bottom;
  final VoidCallback? onBack;
  final Widget? leading;
  final double radius;
  final Gradient gradient;
  final Widget? titleWidget;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
        boxShadow: AppColors.softShadow(AppColors.primary, .28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -50,
              end: -40,
              child: _circle(150, .07),
            ),
            PositionedDirectional(
              bottom: -40,
              start: -30,
              child: _circle(110, .06),
            ),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, bottom == null ? 18 : 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            if (showBack)
                              GlassButton(
                                icon: context.backIcon,
                                onTap: onBack ?? () => Navigator.maybePop(context),
                              )
                            else if (leading != null)
                              leading!,
                            const SizedBox(width: 12),
                            Expanded(
                              child: titleWidget ??
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 23,
                                          fontWeight: FontWeight.w900,
                                          height: 1.2,
                                        ),
                                      ),
                                      if (subtitle != null)
                                        Text(
                                          subtitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: .8),
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                            ),
                            for (final a in actions) ...[const SizedBox(width: 8), a],
                          ],
                        ),
                        if (bottom != null) ...[const SizedBox(height: 14), bottom!],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double s, double a) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: a),
        ),
      );
}

/// Frosted container inside the header (search pill, stat strip, ...).
class HeaderStrip extends StatelessWidget {
  const HeaderStrip({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: .2)),
        ),
        child: child,
      );
}
