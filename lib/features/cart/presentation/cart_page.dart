import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../catalog/domain/catalog.dart';
import '../../catalog/presentation/product_widgets.dart';
import '../domain/cart.dart';
import 'cart_controller.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _coupon = TextEditingController();
  String? _couponMsg;
  bool _couponOk = false;

  @override
  void initState() {
    super.initState();
    final c = context.read<CartController>().couponCode;
    if (c != null) {
      _coupon.text = c;
      _couponOk = true;
    }
  }

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _apply() {
    final cart = context.read<CartController>();
    FocusScope.of(context).unfocus();
    final r = cart.applyCoupon(_coupon.text);
    setState(() {
      switch (r) {
        case CouponResult.applied:
          _couponOk = true;
          _couponMsg = null;
          AppToast.success(
              context.t('coupon_applied'),
              context.t(
                  'coupon_saved', {'a': context.money(cart.couponDiscount)}));
        case CouponResult.invalid:
          _couponOk = false;
          _couponMsg = context.t('coupon_invalid');
        case CouponResult.minOrder:
          _couponOk = false;
          _couponMsg = context.t(
              'coupon_min', {'a': context.money(cart.coupon?.minOrder ?? 0)});
      }
    });
  }

  void _share() {
    final cart = context.read<CartController>();
    final catalog = context.read<CatalogRepository>();
    final b = StringBuffer('${context.t('app_name')}\n');
    for (final l in cart.lines) {
      final p = catalog.byId(l.productId);
      if (p != null)
        b.writeln('• ${context.nf(l.qty)} × ${p.name(context.isAr)}');
    }
    for (final e in cart.bundleLines) {
      b.writeln('• ${context.nf(e.qty)} × ${e.bundle.name(context.isAr)}');
    }
    b.writeln('${context.t('total')}: ${context.money(cart.total)}');
    Clipboard.setData(ClipboardData(text: b.toString()));
    AppToast.success(context.t('cart_copied'));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final catalog = context.read<CatalogRepository>();
    final bottom = MediaQuery.paddingOf(context).bottom;

    if (cart.isEmpty) {
      return Scaffold(
        body: Column(children: [
          AppHeader(
              title: context.t('my_cart'),
              subtitle: context.t('n_in_cart', {'n': context.nf(0)})),
          Expanded(
            child: EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: context.t('cart_empty'),
              message: context.t('cart_empty_sub'),
              actionLabel: context.t('start_shopping'),
              onAction: () => Navigator.of(context).popUntil(
                  (r) => r.settings.name == Routes.shell || r.isFirst),
            ),
          ),
        ]),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: context.t('my_cart'),
            subtitle: context.t('n_in_cart', {'n': context.nf(cart.itemCount)}),
            actions: [
              Pressable(
                onTap: _share,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(children: [
                    const Icon(Icons.share_outlined,
                        color: Colors.white, size: 17),
                    const SizedBox(width: 6),
                    Text(context.t('share_cart'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 16, 16, 120 + bottom),
              child: ResponsiveBody(
                maxWidth: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // minimum order note (no free-delivery-by-amount rule anymore)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cart.meetsMinOrder
                            ? AppColors.tealSoft
                            : AppColors.amberSoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(children: [
                        Icon(
                            cart.meetsMinOrder
                                ? Icons.check_circle_rounded
                                : Icons.info_outline_rounded,
                            size: 18,
                            color: cart.meetsMinOrder
                                ? AppColors.teal
                                : const Color(0xFFE0A100)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.t('min_order_note',
                                {'a': context.money(AppConfig.minOrder)}),
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
                      child: Row(children: [
                        Text(context.t('cart_products'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 15)),
                        const Spacer(),
                        Text(context.t('swipe_to_delete'),
                            style: const TextStyle(
                                color: AppColors.gray, fontSize: 11.5)),
                      ]),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: Column(
                        children: [
                          for (final e in cart.bundleLines)
                            Padding(
                              key: ValueKey('b_${e.bundle.id}'),
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CartBundleCard(
                                  bundle: e.bundle, count: e.qty),
                            ),
                          for (final l in cart.lines)
                            Padding(
                              key: ValueKey(l.key),
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CartLineCard(
                                  line: l, product: catalog.byId(l.productId)!),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    AppCard(
                      radius: 26,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.sell_outlined,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(context.t('have_coupon'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                            ]),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                child: TextField(
                                  controller: _coupon,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  textDirection: TextDirection.ltr,
                                  onChanged: (_) =>
                                      setState(() => _couponMsg = null),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1),
                                  decoration: InputDecoration(
                                      hintText: context.t('coupon_hint')),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Pressable(
                                onTap: _apply,
                                haptic: true,
                                child: Container(
                                  height: 52,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 22),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      color: AppColors.plum,
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Text(context.t('apply'),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ]),
                            if (cart.couponActive && _couponOk)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Row(children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: AppColors.teal, size: 16),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      context.t('coupon_saved', {
                                        'a': context.money(cart.couponDiscount)
                                      }),
                                      style: const TextStyle(
                                          color: AppColors.teal,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Pressable(
                                    onTap: () {
                                      cart.removeCoupon();
                                      setState(() {
                                        _coupon.clear();
                                        _couponOk = false;
                                      });
                                    },
                                    child: const Icon(Icons.close_rounded,
                                        size: 18, color: AppColors.gray),
                                  ),
                                ]),
                              ).animate().fadeIn().slideY(begin: .3, end: 0),
                            if (_couponMsg != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(_couponMsg!,
                                    style: const TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ),
                          ]),
                    ),
                    const SizedBox(height: 16),
                    InvoiceCard(
                      subtotal: cart.subtotal,
                      bundleSavings: cart.bundleSavings,
                      couponCode: cart.couponActive ? cart.couponCode : null,
                      couponDiscount: cart.couponDiscount,
                      delivery: cart.deliveryFee,
                      deliveryDiscount: cart.deliveryDiscount,
                      total: cart.total,
                      itemCount: cart.lineCount,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          boxShadow: AppColors.softShadow(Colors.black, .1),
        ),
        child: ResponsiveBody(
          maxWidth: 760,
          child: PrimaryButton(
            label: context.t('checkout_cta'),
            icon: Icons.credit_card_rounded,
            trailing: Text(context.money(cart.total),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900)),
            onTap: () {
              if (!cart.meetsMinOrder) {
                AppToast.error(
                    context.t('min_order_err'),
                    context.t('min_order_note',
                        {'a': context.money(AppConfig.minOrder)}));
                return;
              }
              Navigator.of(context).pushNamed(Routes.checkout);
            },
          ),
        ),
      ),
    );
  }
}

/// An offer package in the cart. Its products are sealed together: the
/// customer can only change HOW MANY packages he wants (add it again = 2 packages),
/// never remove / add single products inside it.
class _CartBundleCard extends StatelessWidget {
  const _CartBundleCard({required this.bundle, required this.count});
  final Bundle bundle;
  final int count;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartController>();
    final catalog = context.read<CatalogRepository>();
    final isAr = context.isAr;
    final full = cart.bundleFullPrice(bundle);
    final total = bundle.price * count;

    return Dismissible(
      key: ValueKey('db_${bundle.id}'),
      direction: DismissDirection.horizontal,
      background: _bundleSwipeBg(Alignment.centerLeft),
      secondaryBackground: _bundleSwipeBg(Alignment.centerRight),
      onDismissed: (_) {
        cart.removeBundle(bundle.id);
        AppToast.info(context.t('removed_from_cart'), bundle.name(isAr));
      },
      child: AppCard(
        radius: 26,
        padding: const EdgeInsets.all(14),
        color: bundle.tint,
        border: Border.all(color: bundle.color.withValues(alpha: .35)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: bundle.color.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.inventory_2_rounded, color: bundle.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      Pill(context.t('bundle_pill'),
                          bg: bundle.color, fg: Colors.white, size: 10),
                      Pill(bundle.badge(isAr),
                          bg: Colors.white, fg: bundle.color, size: 10),
                    ]),
                    const SizedBox(height: 6),
                    Text(bundle.name(isAr),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14.5,
                            height: 1.3)),
                  ]),
            ),
            Pressable(
              onTap: () => cart.removeBundle(bundle.id),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.delete_outline_rounded,
                    color: AppColors.gray, size: 21),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          // sealed contents (read only)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(18)),
            child: Column(children: [
              for (final i in bundle.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    ProductThumb(productId: i.productId, size: 34, radius: 10),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                          catalog.byId(i.productId)?.name(isAr) ?? i.productId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Text('× ${context.nf(i.qty * count)}',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.gray)),
                  ]),
                ),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.lock_outline_rounded, size: 14, color: bundle.color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(context.t('bundle_sealed_note'),
                      style: TextStyle(
                          fontSize: 11, color: bundle.color, height: 1.35)),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            QtyStepper(
              qty: count,
              height: 40,
              onInc: () {
                if (!cart.incrementBundle(bundle.id)) {
                  AppToast.info(context.t(
                      'bundle_max_reached', {'n': context.nf(kMaxBundleQty)}));
                }
              },
              onDec: () => cart.decrementBundle(bundle.id),
            ),
            const SizedBox(width: 12),
            Expanded(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(context.money(total),
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: bundle.color)),
                if (full > bundle.price)
                  Text(context.money(full * count),
                      style: const TextStyle(
                          color: AppColors.gray,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough)),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (count > 1)
              Pill(context.t('bundle_n_packages', {'n': context.nf(count)}),
                  bg: Colors.white, fg: bundle.color, size: 10.5),
          ]),
        ]),
      ),
    );
  }

  Widget _bundleSwipeBg(Alignment a) => Container(
        alignment: a,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
            color: AppColors.danger, borderRadius: BorderRadius.circular(26)),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      );
}

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({required this.line, required this.product});
  final CartLine line;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartController>();
    final isAr = context.isAr;
    final total = cart.lineTotal(line);
    final unitLabel = line.option != null
        ? product.packLabel(context, line.option)
        : product.unit(isAr);

    return Dismissible(
      key: ValueKey('d_${line.key}'),
      direction: DismissDirection.horizontal,
      background: _swipeBg(Alignment.centerLeft),
      secondaryBackground: _swipeBg(Alignment.centerRight),
      onDismissed: (_) {
        cart.remove(line.key);
        AppToast.info(context.t('removed_from_cart'), product.name(isAr));
      },
      child: AppCard(
        radius: 26,
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Pressable(
              onTap: () => Navigator.of(context).pushNamed(Routes.product,
                  arguments: ProductArgs(product.id, 'cart_${line.key}')),
              child: Hero(
                tag: 'cart_${line.key}',
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(20)),
                  child: ProductImage(product),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name(isAr),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            height: 1.3)),
                    Text('${context.t('weight')}: $unitLabel',
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 11.5)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text(context.money(total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: AppColors.primary)),
                      if (line.qty > 1 || product.bogo)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Text(
                            product.bogo
                                ? '(${context.t('bogo_badge')})'
                                : '(${context.nf(line.qty)} × ${context.nf(product.price * (line.option ?? 1))})',
                            style: const TextStyle(
                                color: AppColors.gray, fontSize: 11),
                          ),
                        ),
                    ]),
                  ]),
            ),
            Pressable(
              onTap: () => cart.remove(line.key),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.delete_outline_rounded,
                    color: AppColors.gray, size: 21),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            QtyStepper(
              qty: line.qty,
              height: 40,
              onInc: () {
                if (!cart.increment(line.key)) {
                  AppToast.info(context
                      .t('stock_limit', {'n': context.nf(product.stock)}));
                }
              },
              onDec: () => cart.decrement(line.key),
            ),
            const Spacer(),
            if (product.family && !product.bogo && line.qty >= 3)
              Pill(context.t('family_applied'),
                  bg: AppColors.pinkSoft, fg: AppColors.primary),
          ]),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
                color: AppColors.grayLight,
                borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Icon(Icons.swap_horiz_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(context.t('if_unavailable'),
                  style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.gray,
                      fontWeight: FontWeight.w700)),
              const Spacer(),
              _SubDropdown(line: line),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _swipeBg(Alignment a) => Container(
        alignment: a,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
            color: AppColors.danger, borderRadius: BorderRadius.circular(26)),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      );
}

class _SubDropdown extends StatelessWidget {
  const _SubDropdown({required this.line});
  final CartLine line;
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartController>();
    return DropdownButtonHideUnderline(
      child: DropdownButton<Substitution>(
        value: line.sub,
        isDense: true,
        borderRadius: BorderRadius.circular(18),
        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        style: const TextStyle(
            fontFamily: null,
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 12),
        items: [
          for (final s in Substitution.values)
            DropdownMenuItem(
              value: s,
              child: Text(context.t('sub_${s.name}'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12)),
            ),
        ],
        onChanged: (v) {
          if (v != null) cart.setSubstitution(line.key, v);
        },
      ),
    );
  }
}

/// Invoice summary reused by cart & checkout.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    super.key,
    required this.subtotal,
    required this.bundleSavings,
    required this.couponDiscount,
    required this.delivery,
    required this.total,
    required this.itemCount,
    this.deliveryDiscount = 0,
    this.couponCode,
  });
  final double subtotal, bundleSavings, couponDiscount, delivery, total;

  /// Offer-package discount already taken off [delivery] (shown as its own row).
  final double deliveryDiscount;
  final int itemCount;
  final String? couponCode;

  @override
  Widget build(BuildContext context) {
    Widget row(String l, Widget v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Text(l,
                style: const TextStyle(color: AppColors.gray, fontSize: 13)),
            const Spacer(),
            v,
          ]),
        );
    final vat = (subtotal - bundleSavings - couponDiscount) *
        .0; // prices are VAT-inclusive
    return AppCard(
      radius: 26,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.receipt_long_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Text(context.t('invoice_summary'),
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        const SizedBox(height: 8),
        row(
            context.t('subtotal_n', {'n': context.nf(itemCount)}),
            Text(context.money(subtotal),
                style: const TextStyle(fontWeight: FontWeight.w800))),
        if (bundleSavings > 0)
          row(
              context.t('bundle_discount'),
              Text('- ${context.money(bundleSavings)}',
                  style: const TextStyle(
                      color: AppColors.teal, fontWeight: FontWeight.w800))),
        if (couponDiscount > 0)
          row(
              context.t('coupon_discount'),
              Row(children: [
                if (couponCode != null)
                  Pill(couponCode!,
                      bg: AppColors.tealSoft, fg: AppColors.teal, size: 10),
                const SizedBox(width: 6),
                Text('- ${context.money(couponDiscount)}',
                    style: const TextStyle(
                        color: AppColors.teal, fontWeight: FontWeight.w800)),
              ])),
        row(
          context.t('delivery_fee'),
          (delivery + deliveryDiscount) == 0
              ? Text(context.t('free'),
                  style: const TextStyle(
                      color: AppColors.teal, fontWeight: FontWeight.w900))
              : Text(context.money(delivery + deliveryDiscount),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        if (deliveryDiscount > 0)
          row(
              context.t('delivery_discount'),
              Text('- ${context.money(deliveryDiscount)}',
                  style: const TextStyle(
                      color: AppColors.teal, fontWeight: FontWeight.w800))),
        if (vat > 0) row(context.t('vat'), Text(context.money(vat))),
        const SizedBox(height: 6),
        const Divider(),
        const SizedBox(height: 8),
        Row(children: [
          Text(context.t('total_to_pay'),
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text(
                context.money(v.roundToDouble() == v
                    ? v
                    : double.parse(v.toStringAsFixed(2))),
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 24,
                    color: AppColors.primary)),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(context.t('vat_included'),
              style: const TextStyle(color: AppColors.gray, fontSize: 11)),
        ),
      ]),
    );
  }
}
