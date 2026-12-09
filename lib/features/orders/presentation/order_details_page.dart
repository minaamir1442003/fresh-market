import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/common.dart';
import '../../catalog/domain/catalog.dart';
import '../../catalog/presentation/product_widgets.dart';
import '../../home/home_page.dart';
import '../../rewards/reward_widgets.dart';
import '../domain/order.dart';
import 'orders_controller.dart';
import 'orders_page.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final oc = context.watch<OrdersController>();
    final o = oc.byId(orderId);
    if (o == null)
      return Scaffold(
          body:
              Column(children: [AppHeader(title: context.t('order_details'))]));
    final isAr = context.isAr;
    final phase = o.phase(oc.now);
    final ongoing = phase == OrderPhase.active || phase == OrderPhase.scheduled;
    final canCancel = phase == OrderPhase.scheduled ||
        (phase == OrderPhase.active && o.stage(oc.now) < 3);
    final statusKey = phase == OrderPhase.cancelled
        ? 'status_cancelled'
        : phase == OrderPhase.delivered
            ? 'status_delivered'
            : phase == OrderPhase.scheduled
                ? 'status_scheduled'
                : 'status_stage_${o.stage(oc.now)}';

    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('order_details'), subtitle: '#${o.id}'),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 40 + MediaQuery.paddingOf(context).bottom),
            child: ResponsiveBody(
              maxWidth: 760,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      radius: 26,
                      child: Column(children: [
                        Row(children: [
                          Pill(context.t(statusKey),
                              bg: phase == OrderPhase.delivered
                                  ? AppColors.tealSoft
                                  : phase == OrderPhase.cancelled
                                      ? AppColors.grayLight
                                      : AppColors.pinkSoft,
                              fg: phase == OrderPhase.delivered
                                  ? AppColors.teal
                                  : phase == OrderPhase.cancelled
                                      ? AppColors.gray
                                      : AppColors.primary,
                              dot: ongoing,
                              size: 12),
                          const Spacer(),
                          Text(
                              '${context.date(o.createdAt)} · ${context.time(o.createdAt)}',
                              style: const TextStyle(
                                  color: AppColors.gray, fontSize: 12)),
                        ]),
                        const Divider(height: 24),
                        _kv(context.t('delivery_address'), o.address(isAr),
                            Icons.place_outlined),
                        _kv(
                            context.t('delivery_time'),
                            o.scheduled
                                ? '${context.date(o.scheduledAt!)} · ${o.slot(isAr)}'
                                : context.t('instant'),
                            Icons.schedule_rounded),
                        _kv(
                            context.t('payment_method'),
                            o.paymentNote.isEmpty
                                ? context.t('pay_${o.paymentId}_short')
                                : '${context.t('pay_${o.paymentId}_short')} (${context.digits(o.paymentNote)})',
                            Icons.payments_outlined),
                        if (o.note.isNotEmpty)
                          _kv(context.t('order_note'), o.note,
                              Icons.edit_note_rounded),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
                      child: Text(
                          context.t('order_items_n',
                              {'n': context.nf(o.items.length)}),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 15)),
                    ),
                    AppCard(
                      radius: 26,
                      child: Column(children: [
                        for (final (i, it) in o.items.indexed) ...[
                          if (i > 0) const Divider(height: 20),
                          Row(children: [
                            ProductThumb(productId: it.productId, size: 54),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(it.name(isAr),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5)),
                                    Text(
                                      '${context.nf(it.qty)} × ${_itemUnit(context, it)}',
                                      style: const TextStyle(
                                          color: AppColors.gray,
                                          fontSize: 11.5),
                                    ),
                                  ]),
                            ),
                            Text(context.money(it.lineTotal),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900)),
                          ]),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      radius: 26,
                      child: Column(children: [
                        _sum(context.t('subtotal'), context.money(o.subtotal)),
                        if (o.discount > 0)
                          _sum(context.t('discount'),
                              '- ${context.money(o.discount)}',
                              color: AppColors.teal),
                        _sum(
                            context.t('delivery_fee'),
                            o.deliveryFee == 0
                                ? context.t('free')
                                : context.money(o.deliveryFee),
                            color: o.deliveryFee == 0 ? AppColors.teal : null),
                        const Divider(height: 24),
                        Row(children: [
                          Text(context.t('total'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900, fontSize: 16)),
                          const Spacer(),
                          Text(context.money(o.total),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                  color: AppColors.primary)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    GiftBanner(order: o),
                    if (phase == OrderPhase.active)
                      PrimaryButton(
                        label: context.t('track_live'),
                        icon: Icons.near_me_rounded,
                        onTap: () => Navigator.of(context)
                            .pushNamed(Routes.tracking, arguments: o.id),
                      ),
                    if (phase == OrderPhase.delivered ||
                        phase == OrderPhase.cancelled) ...[
                      PrimaryButton(
                        label: context.t('reorder'),
                        icon: Icons.replay_rounded,
                        onTap: () => reorder(
                            context,
                            o.items
                                .map((e) => (e.productId, e.qty, e.option))
                                .toList()),
                      ),
                      if (phase == OrderPhase.delivered) ...[
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: o.rating == null
                              ? context.t('rate_order')
                              : context.t('edit_rating'),
                          icon: Icons.star_rounded,
                          outlined: true,
                          onTap: () => rateOrderSheet(context, o),
                        ),
                      ],
                    ],
                    if (canCancel) ...[
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: context.t('cancel_order'),
                        icon: Icons.cancel_outlined,
                        color: AppColors.danger,
                        outlined: true,
                        onTap: () async {
                          final ok = await confirmDialog(
                            context,
                            title: context.t('cancel_order'),
                            message: context.t('cancel_confirm'),
                            confirmLabel: context.t('yes_cancel'),
                            cancelLabel: context.t('no_keep'),
                            danger: true,
                          );
                          if (ok && context.mounted) {
                            context.read<OrdersController>().cancel(o.id);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    Center(
                      child: Pressable(
                        onTap: () =>
                            Navigator.of(context).pushNamed(Routes.help),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(context.t('need_help_order'),
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                        ),
                      ),
                    ),
                  ]).animate().fadeIn(duration: 350.ms),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _kv(String k, String v, IconData i) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(k,
              style: const TextStyle(color: AppColors.gray, fontSize: 12.5)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(v,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12.5))),
        ]),
      );

  Widget _sum(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(k, style: const TextStyle(color: AppColors.gray, fontSize: 13)),
          const Spacer(),
          Text(v, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ]),
      );
}

/// "2 kg" / "Carton (12)" / the normal unit of an ordered item.
String _itemUnit(BuildContext context, OrderItem it) {
  final isAr = context.isAr;
  if (it.option == null) return it.unit(isAr);
  final p = context.read<CatalogRepository>().byId(it.productId);
  if (p == null) return '${context.nf(it.option!)} ${isAr ? 'كجم' : 'kg'}';
  return p.packLabel(context, it.option);
}
