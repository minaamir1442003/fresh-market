import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/common.dart';
import '../orders/presentation/orders_controller.dart';
import 'reward_widgets.dart';
import 'rewards_controller.dart';

/// "My points": balance, gifts waiting to be scratched, and the history.
class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rewards = context.watch<RewardsController>();
    final oc = context.watch<OrdersController>();
    final pending = oc.orders.where((o) => rewards.canClaim(o, oc.now)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('my_points'), subtitle: context.t('points_sub')),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 24 + bottom),
            children: [
              ResponsiveBody(
                maxWidth: 560,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // balance
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppColors.plumGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: AppColors.softShadow(AppColors.plum, .3),
                    ),
                    child: Row(children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.stars_rounded, color: AppColors.ink, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(context.t('points_balance'),
                              style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13)),
                          Text('${context.nf(rewards.points)} ${context.t('points_unit')}',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                        ]),
                      ),
                    ]),
                  ).animate().fadeIn().slideY(begin: .1, end: 0),
                  const SizedBox(height: 18),

                  // gifts waiting
                  if (pending.isNotEmpty) ...[
                    Text(context.t('points_pending'),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 10),
                    for (final o in pending) GiftBanner(order: o, compact: true, margin: const EdgeInsets.only(bottom: 10)),
                    const SizedBox(height: 8),
                  ],

                  // how it works
                  AppCard(
                    radius: 26,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(context.t('points_how_t'),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
                      const SizedBox(height: 12),
                      _step(context, 1, Icons.shopping_basket_rounded, context.t('points_how_1')),
                      _step(context, 2, Icons.local_shipping_rounded, context.t('points_how_2')),
                      _step(context, 3, Icons.card_giftcard_rounded, context.t('points_how_3'), last: true),
                    ]),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: .1, end: 0),
                  const SizedBox(height: 20),

                  // history
                  Text(context.t('points_history'),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (rewards.history.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(context.t('points_empty'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.gray, height: 1.6)),
                    )
                  else
                    for (var i = 0; i < rewards.history.length; i++)
                      _historyTile(context, rewards.history[i], i),
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _step(BuildContext context, int n, IconData icon, String text, {bool last = false}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.pinkSoft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.primary, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5))),
        ]),
      );

  Widget _historyTile(BuildContext context, RewardEntry e, int i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          radius: 22,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.card_giftcard_rounded, color: AppColors.amber, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.t('points_from_order', {'id': e.orderId}),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                Text('${context.date(e.at)} · ${context.time(e.at)}',
                    style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
              ]),
            ),
            Text('+${context.nf(e.points)}',
                style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w900, fontSize: 17)),
          ]),
        ).animate(delay: (50 * i).ms).fadeIn().slideY(begin: .08, end: 0),
      );
}
