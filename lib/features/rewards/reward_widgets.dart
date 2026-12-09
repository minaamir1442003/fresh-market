import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/common.dart';
import '../orders/domain/order.dart';
import 'rewards_controller.dart';

/// "Your gift is ready" banner. Shows itself only for a delivered order whose gift
/// has not been claimed yet, otherwise it takes no space at all.
class GiftBanner extends StatelessWidget {
  const GiftBanner({
    super.key,
    required this.order,
    this.compact = false,
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  final AppOrder order;
  final bool compact;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final rewards = context.watch<RewardsController>();
    if (!rewards.canClaim(order, DateTime.now())) return const SizedBox.shrink();

    return Padding(
      padding: margin,
      child: Pressable(
        haptic: true,
        onTap: () => Navigator.of(context).pushNamed(Routes.scratch, arguments: order.id),
        child: Container(
          padding: EdgeInsets.all(compact ? 10 : 14),
          decoration: BoxDecoration(
            gradient: AppColors.headerGradient,
            borderRadius: BorderRadius.circular(compact ? 20 : 24),
            boxShadow: AppColors.softShadow(AppColors.primary, .28),
          ),
          child: Row(children: [
            Container(
              width: compact ? 40 : 50,
              height: compact ? 40 : 50,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(compact ? 14 : 17),
              ),
              child: Icon(Icons.card_giftcard_rounded, color: AppColors.ink, size: compact ? 22 : 27),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.1, 1.1),
                  duration: 800.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  context.t('gift_ready_t'),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: compact ? 13.5 : 15.5,
                  ),
                ),
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      context.t('gift_ready_b'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .88),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 14, vertical: compact ? 8 : 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Text(
                context.t('gift_claim'),
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 11.5 : 12.5,
                ),
              ),
            ),
          ]),
        ),
      )
          .animate()
          .fadeIn(duration: 350.ms)
          .slideY(begin: .15, end: 0)
          .then()
          .shimmer(duration: 1400.ms, color: Colors.white.withValues(alpha: .35)),
    );
  }
}
