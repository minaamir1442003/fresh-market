import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import '../address/presentation/address_controller.dart';
import '../cart/presentation/cart_controller.dart';
import '../cart/presentation/cart_page.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';
import '../orders/presentation/orders_controller.dart';
import '../payments/payments.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _instant = true;
  late DateTime _day;
  int? _slot; // start hour
  final _note = TextEditingController();
  bool _placing = false;

  static const _slotHours = [10, 12, 14, 16, 18, 20];

  @override
  void initState() {
    super.initState();
    _day = DateTime.now();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool _slotAvailable(DateTime day, int hour) {
    final n = DateTime.now();
    final start = DateTime(day.year, day.month, day.day, hour);
    return start.isAfter(n.add(const Duration(minutes: 30)));
  }

  String _slotLabel(BuildContext c, int h) {
    String f(int x) => c.time(DateTime(2000, 1, 1, x));
    return '${f(h)} - ${f(h + 2)}';
  }

  Future<void> _place() async {
    final cart = context.read<CartController>();
    final address = context.read<AddressController>().selected;
    final pay = context.read<PaymentController>();
    final orders = context.read<OrdersController>();
    final catalog = context.read<CatalogRepository>();
    final nav = Navigator.of(context);
    if (address == null) {
      AppToast.error(context.t('choose_address'));
      return;
    }
    if (!_instant && _slot == null) {
      AppToast.error(context.t('choose_slot'));
      return;
    }
    setState(() => _placing = true);
    await Future.delayed(const Duration(milliseconds: 1100));
    DateTime? when;
    var slotAr = '';
    var slotEn = '';
    if (!_instant) {
      when = DateTime(_day.year, _day.month, _day.day, _slot!);
      final f = (int x) {
        final h = x % 12 == 0 ? 12 : x % 12;
        return '$h ${x >= 12 ? 'PM' : 'AM'}';
      };
      slotEn = '${f(_slot!)} - ${f(_slot! + 2)}';
      final g = (int x) {
        final h = x % 12 == 0 ? 12 : x % 12;
        return '${Fmt2.ar('$h')} ${x >= 12 ? 'م' : 'ص'}';
      };
      slotAr = '${g(_slot!)} - ${g(_slot! + 2)}';
    }
    final note = pay.selected == 'card' && pay.cardLast4 != null
        ? pay.cardLast4!
        : pay.selected == 'wallet'
            ? (pay.walletPhone ?? '')
            : '';
    final order = orders.place(
      cart: cart,
      catalog: catalog,
      address: address,
      paymentId: pay.selected,
      paymentNote: note,
      scheduledAt: when,
      slotAr: slotAr,
      slotEn: slotEn,
      note: _note.text.trim(),
    );
    cart.clear();
    if (!mounted) return;
    nav.pushNamedAndRemoveUntil(Routes.orderSuccess,
        (r) => r.settings.name == Routes.shell || r.isFirst,
        arguments: order.id);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final catalog = context.read<CatalogRepository>();
    final addr = context.watch<AddressController>().selected;
    final pay = context.watch<PaymentController>();
    final isAr = context.isAr;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Column(children: [
        AppHeader(
            title: context.t('checkout'), subtitle: context.t('review_order')),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 16, 16, 120 + bottom),
            child: ResponsiveBody(
              maxWidth: 760,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(context.t('delivery_address'), Icons.place_rounded),
                    AppCard(
                      radius: 26,
                      onTap: () => Navigator.of(context)
                          .pushNamed(Routes.addresses, arguments: true),
                      child: Row(children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              color: AppColors.pinkSoft,
                              borderRadius: BorderRadius.circular(16)),
                          child: Icon(_typeIcon(addr?.type),
                              color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: addr == null
                              ? Text(context.t('choose_address'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                      Text(context.t(addr.type),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14.5)),
                                      Text(addr.line(isAr),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: AppColors.gray,
                                              fontSize: 12)),
                                    ]),
                        ),
                        Text(context.t('change'),
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5)),
                      ]),
                    ),
                    _title(context.t('delivery_time'), Icons.schedule_rounded),
                    Row(children: [
                      Expanded(
                        child: _ModeCard(
                          selected: _instant,
                          icon: Icons.bolt_rounded,
                          color: const Color(0xFFE0A100),
                          title: context.t('instant'),
                          sub: context.t('within_30'),
                          onTap: () => setState(() => _instant = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ModeCard(
                          selected: !_instant,
                          icon: Icons.event_available_rounded,
                          color: AppColors.blue,
                          title: context.t('scheduled'),
                          sub: context.t('pick_slot'),
                          onTap: () => setState(() => _instant = false),
                        ),
                      ),
                    ]),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: _instant
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: AppCard(
                                radius: 26,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        for (var d = 0; d < 3; d++)
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 3),
                                              child: Builder(builder: (c) {
                                                final day = DateTime.now()
                                                    .add(Duration(days: d));
                                                final sel = _day.day == day.day;
                                                return Pressable(
                                                  onTap: () => setState(() {
                                                    _day = day;
                                                    _slot = null;
                                                  }),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 220),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 10),
                                                    decoration: BoxDecoration(
                                                      color: sel
                                                          ? AppColors.primary
                                                          : AppColors.grayLight,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                    ),
                                                    child: Column(children: [
                                                      Text(
                                                          d == 0
                                                              ? context
                                                                  .t('today')
                                                              : d == 1
                                                                  ? context.t(
                                                                      'tomorrow')
                                                                  : context.t(
                                                                      'wd_${day.weekday}'),
                                                          style: TextStyle(
                                                              color: sel
                                                                  ? Colors.white
                                                                  : AppColors
                                                                      .gray,
                                                              fontSize: 11.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700)),
                                                      Text(
                                                          context
                                                              .shortDate(day),
                                                          style: TextStyle(
                                                              color: sel
                                                                  ? Colors.white
                                                                  : AppColors
                                                                      .ink,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                              fontSize: 13)),
                                                    ]),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                      ]),
                                      const SizedBox(height: 14),
                                      Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            for (final h in _slotHours)
                                              Builder(builder: (c) {
                                                final ok =
                                                    _slotAvailable(_day, h);
                                                final sel = _slot == h;
                                                return Pressable(
                                                  onTap: ok
                                                      ? () => setState(
                                                          () => _slot = h)
                                                      : null,
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 220),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 14,
                                                        vertical: 10),
                                                    decoration: BoxDecoration(
                                                      color: sel
                                                          ? AppColors.pinkSoft
                                                          : (ok
                                                              ? Colors.white
                                                              : AppColors
                                                                  .grayLight),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                      border: Border.all(
                                                          color: sel
                                                              ? AppColors
                                                                  .primary
                                                              : AppColors.line,
                                                          width: sel ? 1.8 : 1),
                                                    ),
                                                    child: Text(
                                                        _slotLabel(context, h),
                                                        style: TextStyle(
                                                            fontSize: 12.5,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: !ok
                                                                ? AppColors.gray
                                                                    .withValues(
                                                                        alpha:
                                                                            .6)
                                                                : sel
                                                                    ? AppColors
                                                                        .primary
                                                                    : AppColors
                                                                        .ink,
                                                            decoration: ok
                                                                ? null
                                                                : TextDecoration
                                                                    .lineThrough)),
                                                  ),
                                                );
                                              }),
                                          ]),
                                    ]),
                              ),
                            ),
                    ),
                    _title(context.t('payment_method'),
                        Icons.account_balance_wallet_rounded,
                        action: context.t('manage'),
                        onAction: () =>
                            Navigator.of(context).pushNamed(Routes.payments)),
                    AppCard(
                      radius: 26,
                      padding: const EdgeInsets.all(8),
                      child: Column(children: [
                        _PayRow(
                          icon: Icons.payments_rounded,
                          color: AppColors.teal,
                          title: context.t('pay_cash'),
                          sub: context.t('pay_cash_sub'),
                          selected: pay.selected == 'cash',
                          onTap: () => pay.select('cash'),
                        ),
                        _PayRow(
                          icon: Icons.credit_card_rounded,
                          color: AppColors.blue,
                          title: pay.hasCard
                              ? '${pay.cardBrand == 'visa' ? 'Visa' : 'Mastercard'} •••• ${context.digits(pay.cardLast4!)}'
                              : context.t('pay_card'),
                          sub: pay.hasCard
                              ? pay.cardHolder
                              : context.t('add_card_sub'),
                          selected: pay.selected == 'card',
                          onTap: () {
                            if (pay.hasCard) {
                              pay.select('card');
                            } else {
                              Navigator.of(context).pushNamed(Routes.payments);
                            }
                          },
                        ),
                        _PayRow(
                          icon: Icons.account_balance_wallet_rounded,
                          color: AppColors.purple,
                          title: context.t('pay_wallet'),
                          sub: pay.hasWallet
                              ? context.digits(pay.walletPhone!)
                              : context.t('add_wallet_sub'),
                          selected: pay.selected == 'wallet',
                          onTap: () {
                            if (pay.hasWallet) {
                              pay.select('wallet');
                            } else {
                              Navigator.of(context).pushNamed(Routes.payments);
                            }
                          },
                        ),
                      ]),
                    ),
                    _title(
                        context.t(
                            'order_items_n', {'n': context.nf(cart.lineCount)}),
                        Icons.shopping_basket_rounded),
                    SizedBox(
                      height: 70,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: cart.bundleLines.length + cart.lines.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (c, i) {
                          final nb = cart.bundleLines.length;
                          final bl = i < nb ? cart.bundleLines[i] : null;
                          final l = bl == null ? cart.lines[i - nb] : null;
                          final qty = bl?.qty ?? l!.qty;
                          return Stack(clipBehavior: Clip.none, children: [
                            if (bl != null)
                              Container(
                                width: 66,
                                height: 66,
                                decoration: BoxDecoration(
                                  color: bl.bundle.tint,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: bl.bundle.color
                                          .withValues(alpha: .4)),
                                ),
                                child: Icon(Icons.inventory_2_rounded,
                                    color: bl.bundle.color, size: 30),
                              )
                            else
                              ProductThumb(productId: l!.productId, size: 66),
                            PositionedDirectional(
                              top: -4,
                              end: -4,
                              child: Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.plum,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.5),
                                ),
                                child: Text(context.nf(qty),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900)),
                              ),
                            ),
                          ]);
                        },
                      ),
                    ),
                    _title(context.t('order_note'), Icons.edit_note_rounded),
                    TextField(
                      controller: _note,
                      maxLines: 2,
                      decoration: InputDecoration(
                          hintText: context.t('order_note_hint')),
                    ),
                    const SizedBox(height: 18),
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
                  ]),
            ),
          ),
        ),
      ]),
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
            label: context.t('place_order'),
            icon: Icons.check_circle_outline_rounded,
            loading: _placing,
            trailing: Text(context.money(cart.total),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900)),
            onTap: cart.isEmpty ? null : _place,
          ),
        ),
      ),
    );
  }

  IconData _typeIcon(String? t) => switch (t) {
        'work' => Icons.work_rounded,
        'other' => Icons.apartment_rounded,
        _ => Icons.home_rounded,
      };

  Widget _title(String t, IconData i,
          {String? action, VoidCallback? onAction}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
        child: Row(children: [
          Icon(i, size: 19, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(t,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          const Spacer(),
          if (action != null)
            Pressable(
              onTap: onAction,
              child: Text(action,
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5)),
            ),
        ]),
      );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard(
      {required this.selected,
      required this.icon,
      required this.color,
      required this.title,
      required this.sub,
      required this.onTap});
  final bool selected;
  final IconData icon;
  final Color color;
  final String title, sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: selected ? color : AppColors.line,
              width: selected ? 2 : 1.2),
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: color.withValues(alpha: .2), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 13.5)),
              Text(sub,
                  style: const TextStyle(color: AppColors.gray, fontSize: 11)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow(
      {required this.icon,
      required this.color,
      required this.title,
      required this.sub,
      required this.selected,
      required this.onTap});
  final IconData icon;
  final Color color;
  final String title, sub;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: .98,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.pinkTint : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: .5)
                  : Colors.transparent,
              width: 1.5),
        ),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: color.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 13.5)),
              Text(sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            ]),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.primary : Colors.transparent,
              border: Border.all(
                  color: selected ? AppColors.primary : AppColors.line,
                  width: 2),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
                : null,
          ),
        ]),
      ),
    );
  }
}

/// Tiny helper: Arabic-Indic digits for stored (language-independent) labels.
class Fmt2 {
  static String ar(String s) => Fmt.digits(s, true);
}
