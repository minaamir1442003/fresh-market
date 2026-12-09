import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../cart/presentation/cart_widgets.dart';
import '../../lists/lists_controller.dart';
import '../domain/catalog.dart';
import 'product_widgets.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.args});
  final ProductArgs args;
  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  double _option = 1; // kg for weighted products, items per pack otherwise
  int _tab = 0;

  Product get _p =>
      context.read<CatalogRepository>().byId(widget.args.productId)!;

  double get _unitPrice => _p.price * _option;

  /// The counter starts at 0 and every change is written to the cart straight
  /// away. [_qty] is what the screen shows, so it always moves with the tap.
  late int _qty;

  double? get _opt => _p.normOption(_option);

  @override
  void initState() {
    super.initState();
    _qty = context
        .read<CartController>()
        .qtyOf(widget.args.productId, option: _p.normOption(_option));
  }

  /// Writes the wanted quantity to the cart. The cart never goes above the
  /// product's stock; when it stops there the customer is told why.
  void _setQty(int n) {
    final cart = context.read<CartController>();
    final ok = cart.setProductQty(_p, n < 0 ? 0 : n, option: _opt);
    setState(() => _qty = cart.qtyOf(_p.id, option: _opt));
    if (!ok) {
      AppToast.info(context.t('stock_limit', {'n': context.nf(_p.stock)}));
    }
  }

  void _inc() => _setQty(_qty + 1);

  void _dec() {
    if (_qty > 0) _setQty(_qty - 1);
  }

  /// Switching the weight shows how many of THAT weight are already in the cart.
  void _setOption(double w) {
    setState(() {
      _option = w;
      _qty =
          context.read<CartController>().qtyOf(_p.id, option: _p.normOption(w));
    });
  }

  void _addToList() {
    final lists = context.read<ListsController>();
    final id = _p.id;
    showAppSheet(
      context,
      (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Text(context.t('add_to_list'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 12),
                if (lists.lists.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(context.t('no_lists_yet'),
                        style: const TextStyle(color: AppColors.gray)),
                  ),
                for (final l in lists.lists)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                          color: AppColors.pinkSoft,
                          borderRadius: BorderRadius.circular(14)),
                      child:
                          Icon(listIcon(l.iconKey), color: AppColors.primary),
                    ),
                    title: Text(l.name,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                        '${context.nf(l.items.length)} ${context.t('item')}'),
                    onTap: () {
                      final added = lists.addProduct(l.id, id);
                      Navigator.pop(c);
                      AppToast.success(
                          context
                              .t(added ? 'added_to_list' : 'already_in_list'),
                          l.name);
                    },
                  ),
              ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    final cart = context.watch<CartController>();
    final qty = _qty;
    final line = cart.lineByKey('${p.id}|${_opt ?? 0}');
    // total of what is in the cart for this product (family / 1+1 offers included)
    final lineTotal = line == null ? 0.0 : cart.lineTotal(line);
    final familyOn = p.family && !p.bogo && qty >= 3;
    final catalog = context.read<CatalogRepository>();
    final isAr = context.isAr;
    final similar = catalog.similarTo(p);
    final tag = productTagPill(context, p);
    final expiry = DateTime.now().add(Duration(days: p.shelfDays));
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              AppHeader(
                title: context.t('product_details'),
                radius: 28,
                actions: const [CartButton()],
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 120 + bottom),
                  child: ResponsiveBody(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            height: MediaQuery.sizeOf(context).height < 700
                                ? 240
                                : 300,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: AppColors.cardShadow,
                            ),
                            child: Stack(children: [
                              Positioned.fill(
                                child: Hero(
                                  tag: widget.args.heroTag,
                                  child: Padding(
                                    padding: const EdgeInsets.all(26),
                                    child: ProductImage(p, iconSize: 90),
                                  ),
                                ),
                              ),
                              PositionedDirectional(
                                  top: 14,
                                  start: 14,
                                  child: FavoriteButton(p.id,
                                      size: 42, plain: true)),
                              PositionedDirectional(
                                top: 18,
                                end: 16,
                                child: tag ??
                                    Pill(context.t('farm_fresh'),
                                        bg: AppColors.pinkSoft,
                                        fg: AppColors.primary),
                              ),
                              PositionedDirectional(
                                bottom: 12,
                                end: 12,
                                child: Pressable(
                                  onTap: _addToList,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.grayLight,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.playlist_add_rounded,
                                              size: 18, color: AppColors.plum),
                                          const SizedBox(width: 4),
                                          Text(context.t('add_to_list'),
                                              style: const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.plum)),
                                        ]),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(p.name(isAr),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 22,
                                          height: 1.25)),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.amberSoft,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.star_rounded,
                                            color: AppColors.amber, size: 18),
                                        const SizedBox(width: 3),
                                        Text(context.nf(p.rating),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900)),
                                        Text(' (${context.nf(p.reviews)})',
                                            style: const TextStyle(
                                                color: AppColors.gray,
                                                fontSize: 11)),
                                      ]),
                                ),
                              ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                          child: Text(
                            p.weighted
                                ? context.t('default_weight',
                                    {'w': '1 ${isAr ? 'كجم' : 'kg'}'})
                                : p.unit(isAr),
                            style: const TextStyle(
                                color: AppColors.gray, fontSize: 12.5),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                          child: Row(children: [
                            Text(context.money(_unitPrice),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 30,
                                    color: AppColors.primary)),
                            const SizedBox(width: 10),
                            if (p.hasDiscount) ...[
                              Text(context.money(p.oldPrice! * _option),
                                  style: const TextStyle(
                                      color: AppColors.gray,
                                      decoration: TextDecoration.lineThrough,
                                      fontSize: 14)),
                              const SizedBox(width: 8),
                              Pill(
                                  context.t('you_save', {
                                    'a': context.money(
                                        (p.oldPrice! - p.price) * _option)
                                  }),
                                  bg: AppColors.amberSoft,
                                  fg: const Color(0xFFB07A00)),
                            ],
                          ]),
                        ),
                        _info(
                          icon: Icons.bolt_rounded,
                          color: AppColors.teal,
                          tint: AppColors.tealSoft,
                          title: context.t('instant_available'),
                          sub: context.t('instant_available_sub'),
                        ),
                        if (p.hasPackChoice) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                            child: Text(
                                context.t(p.weighted
                                    ? 'choose_weight'
                                    : 'choose_pack'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14.5)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(children: [
                              for (final pk in p.packs)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    child: _WeightChip(
                                      selected: _option == pk.value,
                                      label: p.weighted
                                          ? '${context.nf(pk.value)} ${isAr ? 'كجم' : 'kg'}'
                                          : (pk.value > 1
                                              ? '${pk.label(isAr)} · ${context.t('pack_pieces', {
                                                      'n': context.nf(pk.value)
                                                    })}'
                                              : pk.label(isAr)),
                                      price: context.money(p.price * pk.value),
                                      onTap: () => _setOption(pk.value),
                                    ),
                                  ),
                                ),
                            ]),
                          ),
                        ],
                        if (p.family)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: familyOn
                                    ? AppColors.pinkSoft
                                    : AppColors.pinkTint,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: familyOn ? .6 : .2)),
                              ),
                              child: Row(children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                      color: AppColors.pinkSoft,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.percent_rounded,
                                      color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(context.t('family_offer'),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14)),
                                        Text(context.t('family_offer_sub'),
                                            style: const TextStyle(
                                                color: AppColors.gray,
                                                fontSize: 11.5)),
                                      ]),
                                ),
                                Pressable(
                                  haptic: true,
                                  // activating the offer puts 3 units in the cart
                                  onTap: familyOn ? null : () => _setQty(3),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: familyOn
                                          ? AppColors.primary
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border:
                                          Border.all(color: AppColors.primary),
                                    ),
                                    child: Text(
                                      context.t(familyOn
                                          ? 'offer_on'
                                          : 'activate_offer'),
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: familyOn
                                              ? Colors.white
                                              : AppColors.primary),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Row(children: [
                            Expanded(
                              child: _miniCard(
                                  Icons.event_rounded,
                                  context.t('expiry'),
                                  context.digits(
                                      '${expiry.year} / ${expiry.month} / ${expiry.day}')),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: p.lowStock
                                  ? _miniCard(
                                      Icons.inventory_2_rounded,
                                      context.t('stock'),
                                      context.t('only_n_left',
                                          {'n': context.nf(p.stock)}),
                                      color: AppColors.primary)
                                  : _miniCard(Icons.inventory_2_rounded,
                                      context.t('stock'), context.t('in_stock'),
                                      color: AppColors.teal),
                            ),
                          ]),
                        ),
                        _info(
                          icon: Icons.verified_user_rounded,
                          color: AppColors.teal,
                          tint: AppColors.grayLight,
                          title: context.t('guarantee'),
                          sub: context.t('guarantee_sub'),
                        ),
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(children: [
                            for (final (i, k) in [
                              'tab_desc',
                              'tab_nutrition',
                              'tab_reviews'
                            ].indexed)
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(end: 22),
                                child: Pressable(
                                  onTap: () => setState(() => _tab = i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    padding: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                            color: _tab == i
                                                ? AppColors.primary
                                                : Colors.transparent,
                                            width: 2.5),
                                      ),
                                    ),
                                    child: Text(
                                      i == 2
                                          ? '${context.t(k)} (${context.nf(p.reviews)})'
                                          : context.t(k),
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13.5,
                                          color: _tab == i
                                              ? AppColors.primary
                                              : AppColors.gray),
                                    ),
                                  ),
                                ),
                              ),
                          ]),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: _tabBody(context, p, catalog),
                          ),
                        ),
                        if (similar.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                            child: Row(children: [
                              const Icon(Icons.auto_awesome_rounded,
                                  color: AppColors.primary, size: 19),
                              const SizedBox(width: 6),
                              Text(context.t('similar_products'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15)),
                            ]),
                          ),
                          SizedBox(
                            height: 270,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: similar.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (c, i) => SizedBox(
                                width: 170,
                                child: ProductCard(similar[i],
                                    heroPrefix: 'sim_${p.id}', index: i),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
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
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: qty == 0
                          ? Text(
                              context.t('qty_hint'),
                              key: const ValueKey('hint'),
                              style: const TextStyle(
                                  color: AppColors.gray,
                                  fontSize: 12.5,
                                  height: 1.4),
                            )
                          : Column(
                              key: const ValueKey('total'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: AppColors.teal, size: 16),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(context.t('added_to_cart'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: AppColors.teal,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800)),
                                  ),
                                ]),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(context.money(lineTotal),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 24,
                                          color: AppColors.primary)),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppCounter(qty: qty, onInc: _inc, onDec: _dec),
                ]),
              ),
            ),
          ).animate().slideY(
              begin: 1, end: 0, duration: 450.ms, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }

  Widget _tabBody(BuildContext context, Product p, CatalogRepository catalog) {
    final isAr = context.isAr;
    if (_tab == 0) {
      return Container(
        key: const ValueKey(0),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.grayLight,
            borderRadius: BorderRadius.circular(20)),
        child: Text(catalog.description(p, isAr),
            style: const TextStyle(
                color: AppColors.gray, height: 1.7, fontSize: 13.5)),
      );
    }
    if (_tab == 1) {
      return Container(
        key: const ValueKey(1),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: AppColors.grayLight,
            borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(context.t('per_100g'),
                  style: const TextStyle(
                      color: AppColors.gray,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          for (final n in catalog.nutrition(p))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                Text(context.t(n.$1),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(context.digits(n.$2),
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ),
        ]),
      );
    }
    final bars = [0.72, 0.18, 0.06, 0.03, 0.01];
    return Container(
      key: const ValueKey(2),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.grayLight, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Column(children: [
          Text(context.nf(p.rating),
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 38)),
          Row(
              children: List.generate(
                  5,
                  (i) => const Icon(Icons.star_rounded,
                      color: AppColors.amber, size: 16))),
          Text('${context.nf(p.reviews)} ${context.t('reviews')}',
              style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
        ]),
        const SizedBox(width: 20),
        Expanded(
          child: Column(children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Text(context.nf(5 - i),
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: bars[i],
                        minHeight: 6,
                        backgroundColor: Colors.white,
                        valueColor:
                            const AlwaysStoppedAnimation(AppColors.amber),
                      ),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _info(
          {required IconData icon,
          required Color color,
          required Color tint,
          required String title,
          required String sub}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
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
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 13.5)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 11.5,
                            height: 1.4)),
                  ]),
            ),
          ]),
        ),
      );

  Widget _miniCard(IconData icon, String label, String value,
          {Color color = AppColors.ink}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: AppColors.grayLight,
            borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 16, color: AppColors.gray),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w900, fontSize: 13.5, color: color)),
        ]),
      );
}

class _WeightChip extends StatelessWidget {
  const _WeightChip(
      {required this.selected,
      required this.label,
      required this.price,
      required this.onTap});
  final bool selected;
  final String label;
  final String price;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.pinkSoft : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.line,
              width: selected ? 2 : 1.2),
        ),
        child: Column(children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: selected ? AppColors.primary : AppColors.ink)),
          const SizedBox(height: 2),
          Text(price,
              style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
        ]),
      ),
    );
  }
}

IconData listIcon(String key) {
  switch (key) {
    case 'breakfast':
      return Icons.free_breakfast_rounded;
    case 'party':
      return Icons.celebration_rounded;
    case 'health':
      return Icons.favorite_rounded;
    case 'baby':
      return Icons.child_friendly_rounded;
    default:
      return Icons.inventory_2_rounded;
  }
}
