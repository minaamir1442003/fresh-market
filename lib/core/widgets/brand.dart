import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/settings/presentation/settings_controller.dart';
import '../theme/app_colors.dart';
import 'common.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72});
  final double size;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size * .3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(Icons.shopping_bag_rounded, color: AppColors.primary, size: size * .52),
          ),
          PositionedDirectional(
            top: -size * .08,
            end: -size * .08,
            child: Container(
              width: size * .34,
              height: size * .34,
              decoration: BoxDecoration(
                color: AppColors.amber,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(Icons.eco_rounded, size: size * .2, color: AppColors.plum),
            ),
          ),
        ],
      ),
    );
  }
}

/// AR / EN switch button (works on any background).
class LangToggle extends StatelessWidget {
  const LangToggle({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    return Pressable(
      haptic: true,
      onTap: s.toggleLang,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark ? AppColors.grayLight : Colors.white.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: dark ? AppColors.line : Colors.white.withValues(alpha: .25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded, size: 17, color: dark ? AppColors.ink : Colors.white),
            const SizedBox(width: 6),
            Text(
              s.isAr ? 'English' : 'العربية',
              style: TextStyle(
                color: dark ? AppColors.ink : Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft translucent circles used as decoration on gradient backgrounds.
class BgBubbles extends StatelessWidget {
  const BgBubbles({super.key});
  @override
  Widget build(BuildContext context) {
    Widget c(double s, double a, {Color col = Colors.white}) => Container(
          width: s,
          height: s,
          decoration: BoxDecoration(shape: BoxShape.circle, color: col.withValues(alpha: a)),
        );
    return Stack(
      children: [
        PositionedDirectional(top: -60, start: -50, child: c(220, .08)),
        PositionedDirectional(top: 120, end: -70, child: c(190, .07)),
        PositionedDirectional(bottom: 160, start: -40, child: c(130, .06)),
        PositionedDirectional(
          bottom: 60,
          end: 30,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.orange.withValues(alpha: .5), width: 3),
            ),
          ),
        ),
      ],
    );
  }
}
