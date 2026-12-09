import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/common.dart';
import '../../home/nav_controller.dart';
import 'orders_controller.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.read<OrdersController>().byId(orderId);
    if (order == null) return const Scaffold();
    final bottom = MediaQuery.paddingOf(context).bottom;
    final payKey = 'pay_${order.paymentId}_short';
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
          child: Stack(children: [
            const BgBubbles(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(22, 20, 22, 20 + bottom),
                  child: ResponsiveBody(
                    maxWidth: 480,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: .2),
                                blurRadius: 40,
                                offset: const Offset(0, 16)),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: AppColors.teal, width: 5),
                            ),
                            child: const Icon(Icons.check_rounded,
                                    color: AppColors.teal, size: 44)
                                .animate(delay: 300.ms)
                                .scale(
                                    begin: const Offset(0, 0),
                                    end: const Offset(1, 1),
                                    duration: 500.ms,
                                    curve: Curves.elasticOut),
                          ),
                        ),
                      )
                          .animate()
                          .scale(
                              begin: const Offset(.2, .2),
                              end: const Offset(1, 1),
                              duration: 700.ms,
                              curve: Curves.elasticOut)
                          .then()
                          .shimmer(
                              duration: 1100.ms, color: AppColors.tealSoft),
                      const SizedBox(height: 26),
                      Text(context.t('order_received'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900))
                          .animate(delay: 350.ms)
                          .fadeIn()
                          .slideY(begin: .4, end: 0),
                      const SizedBox(height: 8),
                      Text(context.t('order_received_sub'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: .88),
                                  height: 1.6,
                                  fontSize: 13.5))
                          .animate(delay: 500.ms)
                          .fadeIn(),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text('${context.t('order_no')}: ',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12.5)),
                            Text('#${order.id}',
                                style: const TextStyle(
                                    color: AppColors.amber,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13)),
                            const Text('|',
                                style: TextStyle(color: Colors.white54)),
                            const Icon(Icons.schedule_rounded,
                                color: AppColors.amber, size: 16),
                            Text(
                              order.scheduled
                                  ? order.slot(context.isAr)
                                  : context.t('within_45'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5),
                            ),
                          ],
                        ),
                      )
                          .animate(delay: 650.ms)
                          .fadeIn()
                          .slideY(begin: .3, end: 0),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30)),
                        child: Column(children: [
                          Row(children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                  color: AppColors.pinkSoft,
                                  borderRadius: BorderRadius.circular(14)),
                              child: const Icon(Icons.receipt_long_rounded,
                                  color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(width: 10),
                            Text(context.t('order_summary'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 16)),
                            const Spacer(),
                            Pill(
                                context.t(order.scheduled
                                    ? 'status_scheduled'
                                    : 'status_preparing'),
                                bg: AppColors.tealSoft,
                                fg: AppColors.teal),
                          ]),
                          const Divider(height: 24),
                          _row(
                              context.t('items_count'),
                              context.t('n_fresh',
                                  {'n': context.nf(order.itemCount)})),
                          _row(context.t('delivery_address'),
                              order.address(context.isAr)),
                          _row(context.t('payment_method'), context.t(payKey)),
                          const SizedBox(height: 4),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(children: [
                            Text(context.t('total_amount'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 15)),
                            const Spacer(),
                            Text(context.money(order.total),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 26,
                                    color: AppColors.primary)),
                          ]),
                        ]),
                      )
                          .animate(delay: 800.ms)
                          .fadeIn()
                          .slideY(begin: .2, end: 0),
                      if (AppConfig.rewardsEnabled) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(children: [
                            const Icon(Icons.card_giftcard_rounded,
                                color: AppColors.amber, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(context.t('gift_after_order'),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5)),
                            ),
                          ]),
                        )
                            .animate(delay: 900.ms)
                            .fadeIn()
                            .slideY(begin: .3, end: 0),
                      ],
                      const SizedBox(height: 24),
                      Pressable(
                        haptic: true,
                        onTap: () => Navigator.of(context).pushReplacementNamed(
                            Routes.tracking,
                            arguments: order.id),
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22)),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.route_rounded,
                                    color: AppColors.primary),
                                const SizedBox(width: 10),
                                Text(context.t('track_live'),
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15)),
                              ]),
                        ),
                      )
                          .animate(delay: 1000.ms)
                          .fadeIn()
                          .slideY(begin: .4, end: 0),
                      const SizedBox(height: 12),
                      Pressable(
                        onTap: () {
                          context.read<NavController>().go(0);
                          Navigator.of(context).pushNamedAndRemoveUntil(
                              Routes.shell, (r) => false);
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(22),
                            border:
                                Border.all(color: Colors.white54, width: 1.5),
                          ),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.home_rounded,
                                    color: Colors.white),
                                const SizedBox(width: 10),
                                Text(context.t('back_home'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15)),
                              ]),
                        ),
                      )
                          .animate(delay: 1100.ms)
                          .fadeIn()
                          .slideY(begin: .4, end: 0),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l, style: const TextStyle(color: AppColors.gray, fontSize: 13)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(v,
                textAlign: TextAlign.end,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ]),
      );
}
