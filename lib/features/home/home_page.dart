import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/asset_image.dart';
import '../../core/widgets/common.dart';
import '../address/presentation/address_controller.dart';
import '../cart/presentation/cart_controller.dart';
import '../cart/presentation/cart_widgets.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';
import '../notifications/presentation/notifications_controller.dart';
import '../orders/presentation/orders_controller.dart';
import 'nav_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final cats = catalog.categories;
    final best = catalog.bestSellers.take(6).toList();
    final deals = catalog.flashDeals.take(8).toList();
    final bottomPad = 120.0 + MediaQuery.paddingOf(context).bottom;

    return Column(
      children: [
        const _HomeHeader(),
        Expanded(
          // On tablets / wide windows the content is centered with a max width.
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: LayoutBuilder(builder: (context, box) {
                final w = box.maxWidth;
                // Categories: 4 per row on phones, 8 on wide screens (always 2 full rows max).
                final catCols = w >= 760 ? 8 : 4;
                const gap = 12.0;
                final tileW = (w - 32 - gap * (catCols - 1)) / catCols;
                final tileH = tileW + 32; // square icon tile + label
                final dealW = w >= 600 ? 196.0 : 176.0;
                final dealH = w >= 600 ? 306.0 : 286.0;
                final bundleW = (w - 48).clamp(260.0, 340.0).toDouble();

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics()),
                  slivers: [
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    const SliverToBoxAdapter(child: _Banners()),
                    SliverToBoxAdapter(
                      child: SectionTitle(
                        context.t('categories'),
                        actionLabel: context.t('view_all'),
                        onAction: () => context.read<NavController>().go(1),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: catCols,
                          mainAxisExtent: tileH,
                          crossAxisSpacing: gap,
                          mainAxisSpacing: gap,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (c, i) => i == 0
                              ? const _OffersTile()
                              : _CategoryTile(cats[i - 1], index: i),
                          childCount: 8,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    const SliverToBoxAdapter(child: _DeliveryModes()),
                    const SliverToBoxAdapter(child: SizedBox(height: 14)),
                    SliverToBoxAdapter(
                      child: SectionTitle(
                        context.t('todays_deals'),
                        trailing: const _Countdown(),
                        actionLabel: context.t('view_all'),
                        onAction: () => context.read<NavController>().go(2),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: dealH,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: deals.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (c, i) => SizedBox(
                              width: dealW,
                              child: ProductCard(deals[i],
                                  heroPrefix: 'deal', index: i)),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: _ReorderCard()),
                    SliverToBoxAdapter(
                        child: SectionTitle(context.t('best_sellers'))),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver:
                          ProductSliverGrid(products: best, heroPrefix: 'best'),
                    ),
                    SliverToBoxAdapter(
                      child: SectionTitle(
                        context.t('bundles'),
                        trailing: Pill(
                            context.t('save_up_to', {'p': context.nf(25)}),
                            bg: AppColors.tealSoft,
                            fg: AppColors.teal),
                      ),
                    ),
                    SliverToBoxAdapter(
                        child: _BundlesList(
                            bundles: catalog.bundles, cardWidth: bundleW)),
                    const SliverToBoxAdapter(child: _SmartListsPromo()),
                    SliverToBoxAdapter(child: SizedBox(height: bottomPad)),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();
  @override
  Widget build(BuildContext context) {
    final addr = context.watch<AddressController>().selected;
    final unread =
        context.select<NotificationsController, int>((n) => n.unread);
    return AppHeader(
      title: '',
      showBack: false,
      radius: 30,
      titleWidget: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Pressable(
          onTap: () => Navigator.of(context).pushNamed(Routes.addresses),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.plum,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.place_rounded,
                    color: AppColors.amber, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${context.t('deliver_to')} ${addr?.area(context.isAr).split(RegExp('[،,]')).first ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
      leading: const CartButton(),
      actions: [
        GlassButton(
          icon: Icons.notifications_none_rounded,
          onTap: () => Navigator.of(context).pushNamed(Routes.notifications),
          badge: unread == 0
              ? null
              : Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                  begin: const Offset(.85, .85),
                  end: const Offset(1.15, 1.15),
                  duration: 700.ms),
        ),
      ],
      bottom: Pressable(
        onTap: () => Navigator.of(context).pushNamed(Routes.search),
        child: Hero(
          tag: 'search_bar',
          child: Material(
            color: Colors.transparent,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: AppColors.softShadow(Colors.black, .12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(context.t('search_hint_home'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 13.5)),
                  ),
                  const Icon(Icons.search_rounded, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Banners extends StatefulWidget {
  const _Banners();
  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  double _fraction = .88;
  late PageController _c = PageController(viewportFraction: _fraction);
  Timer? _t;
  int _i = 0;

  static const _bannerIcons = [
    Icons.eco_rounded,
    Icons.egg_alt_rounded,
    Icons.cookie_rounded
  ];

  static const _items = [
    (
      'banner_1',
      'ban1_badge',
      'ban1_t',
      'ban1_s',
      'ban1_cta',
      'produce',
      AppColors.plumGradient
    ),
    (
      'banner_2',
      'ban2_badge',
      'ban2_t',
      'ban2_s',
      'ban2_cta',
      'dairy',
      LinearGradient(colors: [Color(0xFFFFB300), Color(0xFFFF7A2F)])
    ),
    (
      'banner_3',
      'ban3_badge',
      'ban3_t',
      'ban3_s',
      'ban3_cta',
      'snacks',
      LinearGradient(colors: [Color(0xFF00BFA6), Color(0xFF0097A7)])
    ),
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_c.hasClients) return;
      _c.animateToPage((_i + 1) % _items.length,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic);
    });
  }

  /// Rebuilds the controller when the available width changes (rotation, tablet, window resize).
  void _ensureController(double fraction) {
    if ((fraction - _fraction).abs() < .001) return;
    final old = _c;
    _fraction = fraction;
    _c = PageController(viewportFraction: fraction, initialPage: _i);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      // phone: one banner + a peek of the next. tablet: 2 banners. wide: ~2 banners.
      final fraction = w >= 900 ? .5 : (w >= 600 ? .7 : .88);
      _ensureController(fraction);
      final itemW =
          w * fraction - 10; // minus the horizontal padding of each page
      final h = (itemW * .52).clamp(158.0, 230.0).toDouble();
      final textW = itemW * .52;
      final titleSize = (itemW * .063).clamp(17.0, 24.0).toDouble();
      final pad = itemW > 420 ? 22.0 : 16.0;

      return Column(
        children: [
          SizedBox(
            height: h,
            child: PageView.builder(
              controller: _c,
              itemCount: _items.length,
              onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (c, i) {
                final b = _items[i];
                return AnimatedPadding(
                  duration: const Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(
                      horizontal: 5, vertical: _i == i ? 0 : 8),
                  child: Pressable(
                    scale: .98,
                    onTap: () => Navigator.of(context)
                        .pushNamed(Routes.category, arguments: b.$6),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: b.$7,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: AppColors.softShadow(AppColors.plum, .18),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Stack(
                          children: [
                            // soft decorative bubbles
                            PositionedDirectional(
                                top: -46, start: -36, child: _Bubble(140, .08)),
                            PositionedDirectional(
                                bottom: -60,
                                end: itemW * .3,
                                child: _Bubble(150, .07)),
                            // picture in a rounded glass frame (shows a big icon until real art is added)
                            PositionedDirectional(
                              end: 12,
                              top: 12,
                              bottom: 12,
                              width: itemW * .36,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: .35),
                                      width: 1.2),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Image.asset(
                                    'assets/images/banners/${b.$1}.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(
                                          _bannerIcons[i % _bannerIcons.length],
                                          size: (itemW * .17)
                                              .clamp(40.0, 72.0)
                                              .toDouble(),
                                          color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(pad),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // The text block scales down instead of overflowing on small screens.
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: AlignmentDirectional.topStart,
                                      child: SizedBox(
                                        width: textW,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Pill(context.t(b.$2),
                                                bg: AppColors.tealSoft,
                                                fg: AppColors.teal,
                                                size: 11),
                                            const SizedBox(height: 8),
                                            Text(context.t(b.$3),
                                                maxLines: 2,
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: titleSize,
                                                    fontWeight: FontWeight.w900,
                                                    height: 1.25)),
                                            const SizedBox(height: 4),
                                            Text(context.t(b.$4),
                                                style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(alpha: .85),
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(context.t(b.$5),
                                              style: const TextStyle(
                                                  color: AppColors.plum,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 12.5)),
                                          const SizedBox(width: 4),
                                          Icon(context.chevron,
                                              size: 16, color: AppColors.plum),
                                        ]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _items.length,
              (d) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: d == _i ? 24 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: d == _i ? AppColors.primary : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms);
    });
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.size, this.alpha);
  final double size;
  final double alpha;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: alpha)),
        ),
      );
}

/// Square rounded tile + label under it (shared by the offers tile and category tiles).
class _TileShell extends StatelessWidget {
  const _TileShell(
      {required this.tile,
      required this.label,
      required this.onTap,
      this.labelColor});
  final Widget tile;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(child: tile),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                  color: labelColor ?? AppColors.ink)),
        ],
      ),
    );
  }
}

class _OffersTile extends StatelessWidget {
  const _OffersTile();
  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: () => context.read<NavController>().go(2),
      label: context.t('nav_offers'),
      labelColor: AppColors.primary,
      tile: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.primaryLight, AppColors.primaryDark],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softShadow(AppColors.primary, .28),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PositionedDirectional(top: -14, end: -14, child: _Bubble(46, .14)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.percent_rounded,
                          color: Colors.white, size: 34)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .rotate(begin: -.04, end: .04, duration: 1200.ms),
                  const SizedBox(height: 4),
                  Pill(context.t('up_to_50'),
                      bg: AppColors.amber, fg: AppColors.ink, size: 9.5),
                ]),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(.9, .9));
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.cat, {required this.index});
  final Category cat;
  final int index;
  @override
  Widget build(BuildContext context) {
    return _TileShell(
      onTap: () =>
          Navigator.of(context).pushNamed(Routes.category, arguments: cat.id),
      label: cat.name(context.isAr),
      tile: Hero(
        tag: 'hcat_${cat.id}',
        child: Container(
          decoration: BoxDecoration(
            color: cat.tint,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cat.color.withValues(alpha: .14)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(21),
            child: AssetImageBox(
              path: cat.image,
              fit: BoxFit.cover,
              fallbackIcon: cat.icon,
              fallbackColor: cat.color,
              fallbackTint: cat.tint,
              iconSize: 32,
            ),
          ),
        ),
      ),
    )
        .animate(delay: (50 * index).ms)
        .fadeIn(duration: 350.ms)
        .scale(begin: const Offset(.9, .9));
  }
}

class _DeliveryModes extends StatelessWidget {
  const _DeliveryModes();
  @override
  Widget build(BuildContext context) {
    Widget card(IconData icon, Color c, Color tint, String t, String s) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.withValues(alpha: .15)),
            ),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: c.withValues(alpha: .2), shape: BoxShape.circle),
                child: Icon(icon, color: c, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 13.5)),
                      Text(s,
                          style: const TextStyle(
                              color: AppColors.gray, fontSize: 11)),
                    ]),
              ),
            ]),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        card(
            Icons.bolt_rounded,
            const Color(0xFFE0A100),
            const Color(0xFFFFF8E3),
            context.t('instant'),
            context.t('within_30')),
        const SizedBox(width: 10),
        card(Icons.event_available_rounded, AppColors.blue, AppColors.blueSoft,
            context.t('scheduled'), context.t('pick_slot')),
      ]),
    );
  }
}

/// Counts down to midnight ("deals end in").
class _Countdown extends StatefulWidget {
  const _Countdown();
  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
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
    final n = DateTime.now();
    final end = DateTime(n.year, n.month, n.day + 1);
    final d = end.difference(n);
    String two(int v) => v.toString().padLeft(2, '0');
    final txt = context.digits(
        '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: AppColors.pinkSoft, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.alarm_rounded, size: 15, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(txt,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                fontSize: 12)),
      ]),
    );
  }
}

class _ReorderCard extends StatelessWidget {
  const _ReorderCard();
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersController>();
    final last = orders.history.where((o) => !o.cancelled).firstOrNull;
    if (last == null) return const SizedBox.shrink();
    final days = DateTime.now().difference(last.createdAt).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(context.t('order_again')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            child: Column(children: [
              Row(children: [
                SizedBox(
                  height: 52,
                  child: Stack(
                    children: [
                      for (var i = 0; i < last.items.take(3).length; i++)
                        PositionedDirectional(
                          start: i * 30.0,
                          child: ProductThumb(
                              productId: last.items[i].productId, size: 52),
                        ),
                      const SizedBox(width: 120, height: 52),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.money(last.total),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 17)),
                        Text(
                            '${context.t('prev_order')} · ${context.t('days_ago', {
                                  'n': context.nf(days)
                                })}',
                            style: const TextStyle(
                                color: AppColors.gray, fontSize: 11.5)),
                      ]),
                ),
              ]),
              const SizedBox(height: 12),
              PrimaryButton(
                height: 46,
                label: context.t('reorder'),
                icon: Icons.replay_rounded,
                onTap: () => reorder(
                    context,
                    last.items
                        .map((e) => (e.productId, e.qty, e.option))
                        .toList()),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Adds the items of a previous order to the cart and opens it.
void reorder(BuildContext context, List<(String, int, double?)> items) {
  final cart = context.read<CartController>();
  final catalog = context.read<CatalogRepository>();
  for (final i in items) {
    final p = catalog.byId(i.$1);
    if (p != null) cart.add(p, option: i.$3, qty: i.$2);
  }
  Navigator.of(context).pushNamed(Routes.cart);
}

class _BundlesList extends StatelessWidget {
  const _BundlesList({required this.bundles, required this.cardWidth});
  final List<Bundle> bundles;
  final double cardWidth;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: bundles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (c, i) => BundleCard(bundles[i], width: cardWidth),
      ),
    );
  }
}

class BundleCard extends StatelessWidget {
  const BundleCard(this.bundle, {super.key, this.width});
  final Bundle bundle;
  final double? width;
  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    final catalog = context.read<CatalogRepository>();
    var full = 0.0;
    for (final i in bundle.items) {
      full += (catalog.byId(i.productId)?.price ?? 0) * i.qty;
    }
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bundle.tint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: bundle.color.withValues(alpha: .2)),
      ),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bundle.name(isAr),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 14.5)),
            const SizedBox(height: 2),
            Text(bundle.desc(isAr),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.gray, fontSize: 11, height: 1.3)),
            const Spacer(),
            Row(children: [
              Text(context.money(bundle.price),
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: bundle.color)),
              const SizedBox(width: 6),
              if (full > bundle.price)
                Text(context.money(full),
                    style: const TextStyle(
                        color: AppColors.gray,
                        fontSize: 11,
                        decoration: TextDecoration.lineThrough)),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BundleCartControl(bundle),
            const SizedBox(height: 8),
            Pressable(
              haptic: true,
              onTap: () => Navigator.of(context)
                  .pushNamed(Routes.bundle, arguments: bundle.id),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .7),
                    borderRadius: BorderRadius.circular(12)),
                child: Text(context.t('bundle_view_details'),
                    style: TextStyle(
                        color: bundle.color,
                        fontWeight: FontWeight.w900,
                        fontSize: 11)),
              ),
            ),
          ],
        ),
      ]),
    );
  }
}

class _SmartListsPromo extends StatelessWidget {
  const _SmartListsPromo();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Pressable(
        onTap: () => Navigator.of(context).pushNamed(Routes.lists),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.plumGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppColors.softShadow(AppColors.plum, .3),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.amber, size: 16),
                      const SizedBox(width: 6),
                      Text(context.t('smart_lists'),
                          style: const TextStyle(
                              color: AppColors.amber,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ]),
                    const SizedBox(height: 6),
                    Text(context.t('organize_purchases'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(context.t('lists_promo_sub'),
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: .8),
                            fontSize: 12,
                            height: 1.4)),
                  ]),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Text(context.t('create_list'),
                  style: const TextStyle(
                      color: AppColors.plum,
                      fontWeight: FontWeight.w900,
                      fontSize: 13)),
            ),
          ]),
        ),
      ),
    );
  }
}
