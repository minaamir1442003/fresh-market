import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/common.dart';
import '../cart/presentation/cart_widgets.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});
  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(
        const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final bogo = catalog.bogoDeals;
    final half = catalog.halfPrice;
    final n = DateTime.now();
    final d = DateTime(n.year, n.month, n.day + 1).difference(n);
    final parts = [d.inHours, d.inMinutes % 60, d.inSeconds % 60];
    // Offers are not free delivery: each bundle takes a few EGP off the fee.
    final discs = [for (final b in catalog.bundles) b.deliveryDiscount];
    final minDisc = discs.isEmpty ? 0.0 : discs.reduce((a, b) => a < b ? a : b);
    final maxDisc = discs.isEmpty ? 0.0 : discs.reduce((a, b) => a > b ? a : b);
    return Column(
      children: [
        AppHeader(
          title: context.t('deals_title'),
          subtitle: context.t('mega_savings'),
          showBack: false,
          leading: const CartButton(),
          bottom: HeaderStrip(
            child: Row(children: [
              const Icon(Icons.alarm_rounded, color: AppColors.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('deals_end_in'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
              for (var i = 0; i < 3; i++) ...[
                if (i > 0)
                  const Text(' : ',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w900)),
                Container(
                  width: 38,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 2 ? AppColors.amber : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                      context.digits(parts[i].toString().padLeft(2, '0')),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, color: AppColors.plum)),
                ),
              ],
            ]),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              if (bogo.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionTitle(context.t('buy1get1'),
                      trailing: Pill(context.t('instant_gift'),
                          bg: AppColors.tealSoft, fg: AppColors.teal)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: bogo.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (c, i) => _BogoCard(bogo[i]),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: SectionTitle(context.t('super_bundles'),
                    trailing: Text(
                        context.t('save_up_to_pct', {'p': context.nf(40)}),
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12))),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: catalog.bundles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (c, i) => _BundleBig(catalog.bundles[i]),
                ),
              ),
              if (half.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionTitle(context.t('half_price'),
                      icon: Icons.bolt_rounded,
                      trailing: Text(context.t('limited_qty'),
                          style: const TextStyle(
                              color: AppColors.gray, fontSize: 11.5))),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: ProductSliverGrid(products: half, heroPrefix: 'half'),
                ),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                      16, 22, 16, 140 + MediaQuery.paddingOf(context).bottom),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFFE27A), Color(0xFFFFB300)]),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(children: [
                      const Icon(Icons.local_shipping_rounded,
                          size: 40, color: AppColors.plum),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Pill(context.t('delivery_discount'),
                                  bg: AppColors.plum,
                                  fg: Colors.white,
                                  size: 10),
                              const SizedBox(height: 6),
                              Text(context.t('offers_delivery_disc'),
                                  style: const TextStyle(
                                      color: AppColors.plum,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15)),
                              Text(
                                  context.t('offers_delivery_disc_sub', {
                                    'a': context.nf(minDisc),
                                    'b': context.nf(maxDisc),
                                  }),
                                  style: TextStyle(
                                      color:
                                          AppColors.plum.withValues(alpha: .8),
                                      fontSize: 11.5)),
                            ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BogoCard extends StatelessWidget {
  const _BogoCard(this.p);
  final Product p;
  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    final hero = 'bogo_${p.id}';
    return Pressable(
      scale: .98,
      onTap: () => Navigator.of(context)
          .pushNamed(Routes.product, arguments: ProductArgs(p.id, hero)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
              color: AppColors.teal.withValues(alpha: .4), width: 1.4),
          boxShadow: AppColors.softShadow(AppColors.teal, .1),
        ),
        child: Row(children: [
          Hero(
            tag: hero,
            child: Container(
              width: 92,
              height: 104,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: AppColors.bg, borderRadius: BorderRadius.circular(20)),
              child: ProductImage(p),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Pill(context.t('bogo_badge'),
                  bg: AppColors.teal, fg: Colors.white, size: 10),
              const SizedBox(height: 6),
              Text(p.name(isAr),
                  maxLines: 2,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 14, height: 1.3)),
              Text(context.t('bogo_desc'),
                  style:
                      const TextStyle(color: AppColors.gray, fontSize: 11.5)),
              const SizedBox(height: 8),
              PriceText(p.price,
                  old: p.oldPrice, size: 18, color: AppColors.primary),
            ]),
          ),
          AddToCartControl(p),
        ]),
      ),
    );
  }
}

class _BundleBig extends StatelessWidget {
  const _BundleBig(this.b);
  final Bundle b;
  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final isAr = context.isAr;
    var full = 0.0;
    for (final i in b.items) {
      full += (catalog.byId(i.productId)?.price ?? 0) * i.qty;
    }
    final save = full - b.price;
    void openDetails() =>
        Navigator.of(context).pushNamed(Routes.bundle, arguments: b.id);
    return Pressable(
      scale: .985,
      onTap: openDetails,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Pill(b.badge(isAr), bg: b.tint, fg: b.color),
            const Spacer(),
            if (save > 0)
              Pill(context.t('you_save', {'a': context.money(save)}),
                  bg: AppColors.tealSoft, fg: AppColors.teal),
          ]),
          const SizedBox(height: 10),
          Text(b.name(isAr),
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 2),
          Text(b.desc(isAr),
              style: const TextStyle(
                  color: AppColors.gray, fontSize: 12, height: 1.4)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: b.tint, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                for (final i in b.items.take(4))
                  Expanded(
                    child: Column(children: [
                      ProductThumb(productId: i.productId, size: 56),
                      const SizedBox(height: 4),
                      Text(
                        '${context.nf(i.qty)} × ${catalog.byId(i.productId)?.name(isAr).split(' ').first ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.gray),
                      ),
                    ]),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 10,
            spacing: 10,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text(context.money(b.price),
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        color: b.color)),
                const SizedBox(width: 8),
                Text(context.money(full),
                    style: const TextStyle(
                        color: AppColors.gray,
                        decoration: TextDecoration.lineThrough,
                        fontSize: 12)),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Pressable(
                  haptic: true,
                  onTap: openDetails,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: b.tint,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: b.color.withValues(alpha: .35)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.visibility_rounded, color: b.color, size: 18),
                      const SizedBox(width: 6),
                      Text(context.t('bundle_view_details'),
                          style: TextStyle(
                              color: b.color,
                              fontWeight: FontWeight.w900,
                              fontSize: 13)),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                BundleCartControl(b),
              ]),
            ],
          ),
        ]),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: .08, end: 0);
  }
}
