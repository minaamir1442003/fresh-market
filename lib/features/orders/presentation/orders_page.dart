import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../cart/presentation/cart_widgets.dart';
import '../../catalog/presentation/product_widgets.dart';
import '../../home/home_page.dart';
import '../../home/nav_controller.dart';
import '../../rewards/reward_widgets.dart';
import '../domain/order.dart';
import 'orders_controller.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final oc = context.watch<OrdersController>();
    final current = oc.ongoing;
    final past = oc.history;
    final list = _tab == 0 ? current : past;
    final live =
        current.where((o) => o.phase(oc.now) == OrderPhase.active).firstOrNull;

    return Column(children: [
      AppHeader(
        title: context.t('nav_orders'),
        subtitle: context.t('orders_sub'),
        showBack: false,
        leading: const CartButton(),
        bottom: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: AppColors.plum.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            _tabBtn(context.t('current_orders'), current.length, 0),
            _tabBtn(context.t('past_orders'), past.length, 1),
          ]),
        ),
      ),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: list.isEmpty
              ? EmptyState(
                  key: ValueKey('e$_tab'),
                  icon: Icons.receipt_long_rounded,
                  title: context
                      .t(_tab == 0 ? 'no_current_orders' : 'no_past_orders'),
                  message: context.t('no_orders_sub'),
                  actionLabel: context.t('start_shopping'),
                  onAction: () => context.read<NavController>().go(0),
                )
              : ListView(
                  key: ValueKey('l$_tab'),
                  physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(
                      16, 16, 16, 130 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    if (_tab == 0 && live != null)
                      _LiveBanner(order: live, now: oc.now),
                    if (_tab == 0)
                      for (final o in list) _CurrentCard(order: o, now: oc.now)
                    else ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                        child: Row(children: [
                          const Icon(Icons.history_rounded,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 6),
                          Text(context.t('completed_orders'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900)),
                        ]),
                      ),
                      for (final (i, o) in list.indexed)
                        _PastCard(order: o, index: i),
                    ],
                  ],
                ),
        ),
      ),
    ]);
  }

  Widget _tabBtn(String label, int n, int i) {
    final sel = _tab == i;
    return Expanded(
      child: Pressable(
        onTap: () => setState(() => _tab = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 46,
          decoration: BoxDecoration(
            color: sel ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label,
                style: TextStyle(
                    color: sel ? AppColors.primary : Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(context.nf(n),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _LiveBanner extends StatelessWidget {
  const _LiveBanner({required this.order, required this.now});
  final AppOrder order;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final eta = order.etaMinutes(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.amber.withValues(alpha: .6)),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.delivery_dining_rounded,
                color: AppColors.plum),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveX(begin: -2, end: 2, duration: 700.ms),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.t('order_on_way', {'id': order.id}),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 13.5)),
              Text(
                  context.t(
                      'courier_arrives', {'n': context.nf(eta.clamp(1, 99))}),
                  style:
                      const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            ]),
          ),
          Pressable(
            onTap: () => Navigator.of(context)
                .pushNamed(Routes.tracking, arguments: order.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fade(begin: .3, end: 1, duration: 600.ms),
                const SizedBox(width: 6),
                Text(context.t('track_now'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5)),
              ]),
            ),
          ),
        ]),
      ).animate().fadeIn().slideY(begin: -.1, end: 0),
    );
  }
}

class _CurrentCard extends StatelessWidget {
  const _CurrentCard({required this.order, required this.now});
  final AppOrder order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    final phase = order.phase(now);
    final stage = order.stage(now);
    final sched = phase == OrderPhase.scheduled;
    final statusKey = sched ? 'status_scheduled' : 'status_stage_$stage';
    final eta = order.etaMinutes(now);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        radius: 28,
        onTap: () => Navigator.of(context)
            .pushNamed(Routes.orderDetails, arguments: order.id),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.pinkSoft,
                  borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.receipt_long_rounded,
                  color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${context.t('order_no')} #${order.id}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 15)),
                    Text(
                        '${order.scheduled ? context.t('scheduled') : context.t('instant')} · ${context.shortDate(order.createdAt)} ${context.time(order.createdAt)}',
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 11.5)),
                  ]),
            ),
            Pill(context.t(statusKey),
                bg: sched ? AppColors.blueSoft : AppColors.pinkSoft,
                fg: sched ? AppColors.blue : AppColors.primary,
                dot: true),
          ]),
          const SizedBox(height: 14),
          _StageBar(stage: stage, scheduled: sched),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.grayLight,
                borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Icon(Icons.place_outlined, size: 18, color: AppColors.gray),
              const SizedBox(width: 6),
              Expanded(
                child: Text(order.address(isAr),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.gray)),
              ),
              const Icon(Icons.schedule_rounded,
                  size: 17, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                sched
                    ? order.slot(isAr)
                    : context
                        .t('arrival_in', {'n': context.nf(eta.clamp(1, 99))}),
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: AppColors.primary),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Text(
              context
                  .t('shipment_contents', {'n': context.nf(order.itemCount)}),
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: order.items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (c, i) => Stack(clipBehavior: Clip.none, children: [
                ProductThumb(productId: order.items[i].productId, size: 56),
                PositionedDirectional(
                  top: -4,
                  end: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: AppColors.plum,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5)),
                    child: Text(context.nf(order.items[i].qty),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900)),
                  ),
                ),
              ]),
            ),
          ),
          const Divider(height: 26),
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.t('invoice_total'),
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 11.5)),
                    Text(
                        '${context.money(order.total)} (${context.t('pay_${order.paymentId}_short')})',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: AppColors.plum)),
                  ]),
            ),
            Pressable(
              onTap: () => Navigator.of(context)
                  .pushNamed(Routes.orderDetails, arguments: order.id),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line, width: 1.4),
                ),
                child: Text(context.t('view_invoice'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            ),
            const SizedBox(width: 8),
            if (!sched)
              Pressable(
                onTap: () => Navigator.of(context)
                    .pushNamed(Routes.tracking, arguments: order.id),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppColors.softShadow(AppColors.primary, .3),
                  ),
                  child: Row(children: [
                    const Icon(Icons.near_me_rounded,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(context.t('track_courier'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5)),
                  ]),
                ),
              ),
          ]),
        ]),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: .08, end: 0);
  }
}

class _StageBar extends StatelessWidget {
  const _StageBar({required this.stage, required this.scheduled});
  final int stage;
  final bool scheduled;
  @override
  Widget build(BuildContext context) {
    // 5 steps (received, preparing, packed, picked, on the way)
    final done = scheduled ? -1 : stage.clamp(0, 5);
    return Row(
      children: List.generate(5, (i) {
        final on = i <= done;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                height: 6,
                color: on ? AppColors.primary : AppColors.line,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _PastCard extends StatelessWidget {
  const _PastCard({required this.order, required this.index});
  final AppOrder order;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cancelled = order.cancelled;
    final shown = order.items.take(3).toList();
    final more = order.items.length - shown.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        radius: 26,
        onTap: () => Navigator.of(context)
            .pushNamed(Routes.orderDetails, arguments: order.id),
        child: Column(children: [
          Row(children: [
            Pill(
              context.t(cancelled ? 'status_cancelled' : 'status_delivered'),
              bg: cancelled ? AppColors.grayLight : AppColors.tealSoft,
              fg: cancelled ? AppColors.gray : AppColors.teal,
              icon: cancelled
                  ? Icons.cancel_outlined
                  : Icons.check_circle_rounded,
              size: 12,
            ),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${context.t('order_no')} #${order.id}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 14)),
              Text(
                  '${context.date(order.createdAt)} · ${context.time(order.createdAt)}',
                  style: const TextStyle(color: AppColors.gray, fontSize: 11)),
            ]),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${context.nf(order.itemCount)} ${context.t('items')}',
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 12)),
                    Text(context.money(order.total),
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            color: cancelled ? AppColors.gray : AppColors.plum,
                            decoration:
                                cancelled ? TextDecoration.lineThrough : null)),
                  ]),
            ),
            Row(children: [
              for (final it in shown)
                Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: ProductThumb(productId: it.productId, size: 50)),
              if (more > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: AppColors.grayLight,
                        borderRadius: BorderRadius.circular(16)),
                    child: Text('+${context.nf(more)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.gray)),
                  ),
                ),
            ]),
          ]),
          GiftBanner(
              order: order,
              compact: true,
              margin: const EdgeInsets.only(top: 14)),
          const Divider(height: 24),
          if (cancelled)
            Row(children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  size: 18, color: AppColors.teal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    context.t('refund_note', {'a': context.money(order.total)}),
                    style:
                        const TextStyle(color: AppColors.gray, fontSize: 12)),
              ),
            ])
          else
            Row(children: [
              Pressable(
                onTap: () => reorder(
                    context,
                    order.items
                        .map((e) => (e.productId, e.qty, e.option))
                        .toList()),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                      color: AppColors.pinkSoft,
                      borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const Icon(Icons.replay_rounded,
                        size: 17, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(context.t('reorder'),
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5)),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Pressable(
                onTap: () => rateOrderSheet(context, order),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: order.rating == null
                        ? AppColors.amberSoft
                        : AppColors.grayLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    const Icon(Icons.star_rounded,
                        size: 17, color: AppColors.amber),
                    const SizedBox(width: 4),
                    Text(
                        order.rating == null
                            ? context.t('rate')
                            : context.nf(order.rating!),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 12.5)),
                  ]),
                ),
              ),
              const Spacer(),
              Text(context.t('invoice'),
                  style: const TextStyle(
                      color: AppColors.gray,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const SizedBox(width: 4),
              const Icon(Icons.receipt_long_outlined,
                  size: 17, color: AppColors.gray),
            ]),
        ]),
      ),
    )
        .animate(delay: (60 * index).ms)
        .fadeIn(duration: 350.ms)
        .slideY(begin: .08, end: 0);
  }
}

Future<void> rateOrderSheet(BuildContext context, AppOrder order) {
  final ctrl = context.read<OrdersController>();
  var stars = order.rating ?? 5;
  final comment = TextEditingController(text: order.ratingComment);
  return showAppSheet(
    context,
    (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SheetHandle(),
            Text(context.t('rate_order'),
                style:
                    const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
            const SizedBox(height: 4),
            Text('#${order.id}', style: const TextStyle(color: AppColors.gray)),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                Pressable(
                  onTap: () => set(() => stars = i),
                  child: AnimatedScale(
                    scale: i <= stars ? 1.1 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                          i <= stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 44,
                          color: i <= stars ? AppColors.amber : AppColors.line),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            TextField(
                controller: comment,
                maxLines: 3,
                decoration: InputDecoration(hintText: context.t('rate_hint'))),
            const SizedBox(height: 16),
            PrimaryButton(
              label: context.t('submit'),
              onTap: () {
                ctrl.rate(order.id, stars, comment.text.trim());
                Navigator.pop(c);
                AppToast.success(context.t('thanks_rating'));
              },
            ),
          ]),
        ),
      ),
    ),
  );
}
