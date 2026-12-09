import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/asset_image.dart';
import '../../core/widgets/common.dart';
import '../catalog/presentation/product_widgets.dart';
import '../home/nav_controller.dart';
import 'promo_ad.dart';
import 'promo_service.dart';

/// Opens the promo popup (image + "Browse the offer" button) when it is due.
/// Called by the home shell right after it appears.
class PromoLauncher {
  PromoLauncher._();

  static Future<void> maybeShow(BuildContext context) async {
    final svc = context.read<PromoService>();
    if (!svc.shouldShow) return;

    await Future<void>.delayed(
        const Duration(milliseconds: AppConfig.promoDelayMs));
    if (!context.mounted) return;
    // A notification tap may have opened another screen on top of the home: don't cover it.
    if (ModalRoute.of(context)?.isCurrent != true) return;

    final ad = svc.takeNext();
    final go = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.t('promo_close'),
      barrierColor: Colors.black.withValues(alpha: .66),
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, __, ___) => _PromoCard(ad: ad),
      transitionBuilder: (_, anim, __, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: .86, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );

    if (go == true && context.mounted) _open(context, ad);
  }

  static void _open(BuildContext context, PromoAd ad) {
    final nav = Navigator.of(context);
    switch (ad.action) {
      case PromoAction.offers:
        context.read<NavController>().go(2);
      case PromoAction.categories:
        context.read<NavController>().go(1);
      case PromoAction.search:
        nav.pushNamed(Routes.search, arguments: ad.arg);
      case PromoAction.category:
        if (ad.arg != null) nav.pushNamed(Routes.category, arguments: ad.arg);
      case PromoAction.product:
        if (ad.arg != null) {
          nav.pushNamed(Routes.product,
              arguments: ProductArgs(ad.arg!, 'promo_${ad.arg}'));
        }
    }
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.ad});
  final PromoAd ad;

  @override
  Widget build(BuildContext context) {
    // 4:5 card that always fits the screen (also on small phones / tablets).
    final w = math.min(
        math.min(context.screenW - 48, 380.0), context.screenH * .6 * .8);
    final h = w * 1.25;
    final isAr = context.isAr;

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: w,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Pressable(
                    haptic: true,
                    onTap: () => Navigator.of(context).pop(false),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withValues(alpha: .35)),
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 21),
                    ),
                  ),
                ),
              ).animate(delay: 250.ms).fadeIn(duration: 250.ms),
              const SizedBox(height: 12),
              Pressable(
                scale: .985,
                onTap: () => Navigator.of(context).pop(true),
                child: Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .35),
                        blurRadius: 40,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(fit: StackFit.expand, children: [
                      // .png first, then .jpg, then a pink placeholder (so the app never breaks
                      // while the artwork is still missing).
                      Image.asset(
                        ad.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => AssetImageBox(
                          path: ad.imageJpg,
                          fallbackIcon: Icons.local_offer_rounded,
                          iconSize: 72,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: h * .36,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: .62)
                              ],
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 14,
                        start: 14,
                        child: Pill(
                          context.t('promo_tag'),
                          bg: AppColors.amber,
                          fg: AppColors.ink,
                          icon: Icons.local_fire_department_rounded,
                          size: 11.5,
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 18,
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: AppColors.headerGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow:
                                AppColors.softShadow(AppColors.primary, .45),
                          ),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  context.t('promo_cta'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isAr
                                      ? Icons.arrow_back_rounded
                                      : Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 21,
                                ),
                              ]),
                        )
                            .animate(
                                onPlay: (c) => c.repeat(reverse: true),
                                delay: 700.ms)
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.03, 1.03),
                              duration: 900.ms,
                              curve: Curves.easeInOut,
                            ),
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
