import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import '../cart/presentation/cart_controller.dart';
import '../cart/presentation/cart_widgets.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';

/// Details of an offer package: what is inside, what it saves, and a counter
/// that starts at 0. Every "+" puts one more WHOLE package in the cart
/// (2 = the same package twice); the products inside cannot be edited.
class BundleDetailsPage extends StatelessWidget {
  const BundleDetailsPage({super.key, required this.bundleId});
  final String bundleId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final cart = context.watch<CartController>();
    final isAr = context.isAr;
    final bottom = MediaQuery.paddingOf(context).bottom;

    Bundle? b;
    for (final x in catalog.bundles) {
      if (x.id == bundleId) b = x;
    }
    if (b == null) {
      return Scaffold(
        body: Column(children: [
          AppHeader(title: context.t('bundle_details')),
          Expanded(
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: context.t('bundle_not_found'),
            ),
          ),
        ]),
      );
    }
    final bundle = b;
    final full = cart.bundleFullPrice(bundle);
    final save = full - bundle.price;
    final qty = cart.bundleQty(bundle.id);
    final pct = full > 0 && save > 0 ? (save / full * 100).round() : 0;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              AppHeader(
                title: context.t('bundle_details'),
                radius: 28,
                actions: const [CartButton()],
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 130 + bottom),
                  child: ResponsiveBody(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── hero
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: bundle.tint,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                                color: bundle.color.withValues(alpha: .25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(spacing: 8, runSpacing: 6, children: [
                                Pill(bundle.badge(isAr),
                                    bg: bundle.color, fg: Colors.white),
                                if (pct > 0)
                                  Pill(
                                      context.t('save_up_to_pct',
                                          {'p': context.nf(pct)}),
                                      bg: Colors.white,
                                      fg: bundle.color),
                              ]),
                              const SizedBox(height: 12),
                              Text(bundle.name(isAr),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 22,
                                      height: 1.25)),
                              const SizedBox(height: 6),
                              Text(bundle.desc(isAr),
                                  style: const TextStyle(
                                      color: AppColors.gray,
                                      fontSize: 13,
                                      height: 1.5)),
                              const SizedBox(height: 14),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 10,
                                runSpacing: 6,
                                children: [
                                  Text(context.money(bundle.price),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 30,
                                          color: bundle.color)),
                                  if (save > 0) ...[
                                    Text(context.money(full),
                                        style: const TextStyle(
                                            color: AppColors.gray,
                                            fontSize: 14,
                                            decoration:
                                                TextDecoration.lineThrough)),
                                    Pill(
                                        context.t('you_save',
                                            {'a': context.money(save)}),
                                        bg: AppColors.tealSoft,
                                        fg: AppColors.teal),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: .05, end: 0),

                        // ── delivery discount (offers are NOT free delivery)
                        const SizedBox(height: 14),
                        _infoCard(
                          icon: Icons.local_shipping_rounded,
                          color: AppColors.teal,
                          tint: AppColors.tealSoft,
                          title: context.t('bundle_delivery_disc',
                              {'a': context.money(bundle.deliveryDiscount)}),
                          sub: context.t('bundle_delivery_disc_sub'),
                        ),
                        const SizedBox(height: 10),
                        _infoCard(
                          icon: Icons.lock_outline_rounded,
                          color: bundle.color,
                          tint: AppColors.grayLight,
                          title: context.t('bundle_sealed_title'),
                          sub: context.t('bundle_sealed_note'),
                        ),

                        // ── contents
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
                          child: Row(children: [
                            Text(context.t('bundle_contents'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 16)),
                            const SizedBox(width: 8),
                            Pill(
                                context.t('n_items',
                                    {'n': context.nf(bundle.items.length)}),
                                bg: AppColors.grayLight,
                                fg: AppColors.gray),
                          ]),
                        ),
                        for (final (i, it) in bundle.items.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ItemRow(item: it, color: bundle.color)
                                .animate(delay: (60 * i).ms)
                                .fadeIn(duration: 260.ms)
                                .slideX(begin: .04, end: 0),
                          ),
                        const SizedBox(height: 6),
                        // ── totals
                        AppCard(
                          radius: 24,
                          child: Column(children: [
                            _sumRow(context.t('bundle_items_value'),
                                context.money(full)),
                            if (save > 0)
                              _sumRow(context.t('bundle_discount'),
                                  '- ${context.money(save)}',
                                  color: AppColors.teal),
                            const Divider(height: 18),
                            Row(children: [
                              Text(context.t('bundle_price'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15)),
                              const Spacer(),
                              Text(context.money(bundle.price),
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                      color: bundle.color)),
                            ]),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── bottom bar: only a counter (starts at 0, every + adds a whole package)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: AppColors.softShadow(Colors.black, .1),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: ResponsiveBody(
                maxWidth: 760,
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            qty == 0
                                ? context.t('bundle_price')
                                : context.t('bundle_cart_total',
                                    {'n': context.nf(qty)}),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.gray, fontSize: 12)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                              context
                                  .money(bundle.price * (qty == 0 ? 1 : qty)),
                              style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 24,
                                  color: bundle.color)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppCounter(
                    qty: qty,
                    color: bundle.color,
                    onInc: () {
                      if (!cart.incrementBundle(bundle.id)) {
                        AppToast.info(context.t('bundle_max_reached',
                            {'n': context.nf(kMaxBundleQty)}));
                      }
                    },
                    onDec: () {
                      if (qty > 0) cart.decrementBundle(bundle.id);
                    },
                  ),
                ]),
              ),
            ),
          ).animate().slideY(
              begin: 1, end: 0, duration: 450.ms, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }

  Widget _sumRow(String l, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
            child: Text(l,
                style: const TextStyle(color: AppColors.gray, fontSize: 13)),
          ),
          Text(v, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ]),
      );

  Widget _infoCard(
          {required IconData icon,
          required Color color,
          required Color tint,
          required String title,
          required String sub}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: .25)),
        ),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: color.withValues(alpha: .15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 13.5)),
              const SizedBox(height: 2),
              Text(sub,
                  style: const TextStyle(
                      color: AppColors.gray, fontSize: 11.5, height: 1.4)),
            ]),
          ),
        ]),
      );
}

/// Read-only info card for one product inside the package (no navigation).
class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.color});
  final BundleItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    final p = context.read<CatalogRepository>().byId(item.productId);
    if (p == null) return const SizedBox.shrink();
    Widget chip(IconData icon, String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
              color: AppColors.grayLight,
              borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 13, color: AppColors.gray),
            const SizedBox(width: 4),
            Flexible(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
            ),
          ]),
        );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(22)),
            child: ProductImage(p, iconSize: 36),
          ),
          PositionedDirectional(
            top: -6,
            start: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text('× ${context.nf(item.qty)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12)),
            ),
          ),
        ]),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name(isAr),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 14.5, height: 1.3)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              chip(Icons.scale_rounded,
                  p.weighted ? '1 ${isAr ? 'كجم' : 'kg'}' : p.unit(isAr)),
              chip(Icons.sell_outlined, context.money(p.price)),
              if (item.qty > 1)
                chip(Icons.calculate_outlined,
                    '${context.nf(item.qty)} × ${context.nf(p.price)} = ${context.money(p.price * item.qty)}'),
            ]),
          ]),
        ),
      ]),
    );
  }
}
