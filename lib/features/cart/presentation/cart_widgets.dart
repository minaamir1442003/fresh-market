import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/common.dart';
import 'cart_controller.dart';

/// Header cart icon with a bouncing amber counter.
class CartButton extends StatelessWidget {
  const CartButton({super.key});
  @override
  Widget build(BuildContext context) {
    final count = context.select<CartController, int>((c) => c.itemCount);
    return GlassButton(
      icon: Icons.shopping_cart_outlined,
      onTap: () => Navigator.of(context).pushNamed(Routes.cart),
      badge: count == 0
          ? null
          : Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : context.nf(count),
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.ink),
              ),
            )
              .animate(key: ValueKey(count))
              .scale(begin: const Offset(1.7, 1.7), end: const Offset(1, 1), duration: 380.ms, curve: Curves.elasticOut),
    );
  }
}

/// Floating "View cart" capsule shown above the bottom navigation.
class CartBar extends StatelessWidget {
  const CartBar({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    return Pressable(
      onTap: () => Navigator.of(context).pushNamed(Routes.cart),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softShadow(AppColors.primary, .4),
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_cart_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Text(context.t('view_cart'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(width: 8),
            Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white54, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(context.t('n_items', {'n': context.nf(cart.itemCount)}),
                style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 12.5)),
            const Spacer(),
            Text(context.money(cart.total),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(width: 4),
            Icon(context.chevron, color: Colors.white),
          ],
        ),
      ),
    ).animate().slideY(begin: 1, end: 0, duration: 380.ms, curve: Curves.easeOutBack).fadeIn();
  }
}
