import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/asset_image.dart';
import '../../../core/widgets/common.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../favorites/favorites_controller.dart';
import '../domain/catalog.dart';

class ProductArgs {
  const ProductArgs(this.productId, this.heroTag);
  final String productId;
  final String heroTag;
}

class ProductImage extends StatelessWidget {
  const ProductImage(this.product,
      {super.key, this.fit = BoxFit.contain, this.iconSize = 44});
  final Product product;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final cat =
        context.read<CatalogRepository>().categoryById(product.category);
    return AssetImageBox(
      path: product.image,
      fit: fit,
      fallbackIcon: cat?.icon ?? Icons.shopping_basket_rounded,
      fallbackColor: cat?.color ?? AppColors.primary,
      fallbackTint: cat?.tint ?? AppColors.pinkSoft,
      iconSize: iconSize,
    );
  }
}

/// Small image tile used in lists (order items, cart, etc.)
class ProductThumb extends StatelessWidget {
  const ProductThumb(
      {super.key, required this.productId, this.size = 56, this.radius = 16});
  final String productId;
  final double size;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final p = context.read<CatalogRepository>().byId(productId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: p == null
            ? const Icon(Icons.shopping_basket_rounded, color: AppColors.gray)
            : Padding(
                padding: const EdgeInsets.all(4),
                child: ProductImage(p, iconSize: size * .4),
              ),
      ),
    );
  }
}

Pill? productTagPill(BuildContext context, Product p) {
  switch (p.tag) {
    case ProductTag.freshDaily:
      return Pill(context.t('tag_fresh'),
          bg: AppColors.pinkSoft, fg: AppColors.primary);
    case ProductTag.offer:
      return Pill(context.t('tag_offer', {'p': context.nf(p.discountPercent)}),
          bg: AppColors.amberSoft, fg: const Color(0xFFB07A00));
    case ProductTag.essential:
      return Pill(context.t('tag_essential'),
          bg: AppColors.grayLight, fg: AppColors.ink);
    case ProductTag.backInStock:
      return Pill(context.t('tag_back'),
          bg: AppColors.tealSoft, fg: AppColors.teal, dot: true);
    case ProductTag.bestSeller:
      return Pill(context.t('tag_best'),
          bg: AppColors.pinkSoft, fg: AppColors.plum);
    case ProductTag.bogo:
      return Pill(context.t('tag_bogo'),
          bg: AppColors.tealSoft, fg: AppColors.teal);
    case ProductTag.halfPrice:
      return Pill(context.t('tag_half'),
          bg: AppColors.pinkSoft, fg: AppColors.primary);
    case ProductTag.newItem:
      return Pill(context.t('tag_new'),
          bg: AppColors.purpleSoft, fg: AppColors.purple);
    case ProductTag.none:
      return null;
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.productId,
      {super.key, this.size = 34, this.plain = false});
  final String productId;
  final double size;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final fav =
        context.select<FavoritesController, bool>((f) => f.isFav(productId));
    return Pressable(
      haptic: true,
      onTap: () {
        final now = context.read<FavoritesController>().toggle(productId);
        if (now) {
          AppToast.show(
            title: context.t('fav_added'),
            type: ToastType.success,
            duration: const Duration(milliseconds: 1500),
          );
        }
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: plain ? AppColors.grayLight : AppColors.pinkSoft,
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (c, a) => ScaleTransition(
            scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
            child: c,
          ),
          child: Icon(
            fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(fav),
            size: size * .55,
            color: fav
                ? AppColors.primary
                : (plain ? AppColors.gray : AppColors.primary),
          ),
        ),
      ),
    );
  }
}

/// Big counter used on the product / offer detail pages.
/// Always a gradient pill  [ - ]  n  [ + ]  that starts at 0 (number bounces on every change).
class AppCounter extends StatelessWidget {
  const AppCounter({
    super.key,
    required this.qty,
    required this.onInc,
    required this.onDec,
    this.color = AppColors.primary,
  });
  final int qty;
  final VoidCallback onInc, onDec;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final grad = LinearGradient(
      colors: [
        Color.lerp(color, Colors.white, .12)!,
        Color.lerp(color, Colors.black, .22)!
      ],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    );
    Widget round(IconData i, VoidCallback f, {required bool solid}) =>
        Pressable(
          haptic: true,
          scale: .8,
          onTap: f,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: solid ? Colors.white : Colors.white.withValues(alpha: .22),
              shape: BoxShape.circle,
            ),
            child: Icon(i, size: 26, color: solid ? color : Colors.white),
          ),
        );

    final expanded = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: BorderRadius.circular(40),
        boxShadow: AppColors.softShadow(color, .45),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Opacity(
          opacity: qty == 0 ? .45 : 1,
          child: round(
              qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
              onDec,
              solid: false),
        ),
        SizedBox(
          width: 54,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            transitionBuilder: (c, a) => ScaleTransition(
              scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
              child: FadeTransition(opacity: a, child: c),
            ),
            child: Text(context.nf(qty),
                key: ValueKey(qty),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 24)),
          ),
        ),
        round(Icons.add_rounded, onInc, solid: true),
      ]),
    );

    return expanded;
  }
}

class QtyStepper extends StatelessWidget {
  const QtyStepper(
      {super.key,
      required this.qty,
      required this.onInc,
      required this.onDec,
      this.height = 38,
      this.compact = false});
  final int qty;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback f, bool primary) => Pressable(
          haptic: true,
          onTap: f,
          child: Container(
            width: height - 8,
            height: height - 8,
            decoration: BoxDecoration(
              color: primary ? AppColors.primary : Colors.white,
              shape: BoxShape.circle,
              boxShadow:
                  primary ? AppColors.softShadow(AppColors.primary, .3) : null,
            ),
            child: Icon(i,
                size: 18, color: primary ? Colors.white : AppColors.ink),
          ),
        );
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.grayLight,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
              onDec, false),
          SizedBox(
            width: compact ? 26 : 34,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (c, a) => ScaleTransition(
                  scale: a, child: FadeTransition(opacity: a, child: c)),
              child: Text(
                context.nf(qty),
                key: ValueKey(qty),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ),
          ),
          btn(Icons.add_rounded, onInc, true),
        ],
      ),
    );
  }
}

/// "+" button that turns into a quantity stepper once the product is in the cart.
class AddToCartControl extends StatelessWidget {
  const AddToCartControl(this.product, {super.key});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final qty = context
        .select<CartController, int>((c) => c.totalQtyOfProduct(product.id));
    final cart = context.read<CartController>();
    // the line being changed (weighted products can have several lines)
    String lineKey() => cart.firstKeyOfProduct(product.id) ?? '${product.id}|0';
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (c, a) => ScaleTransition(
          scale: a, child: FadeTransition(opacity: a, child: c)),
      child: qty == 0
          ? Pressable(
              key: const ValueKey('add'),
              haptic: true,
              onTap: () {
                if (product.hasPackChoice) {
                  showPackSheet(context, product);
                  return;
                }
                if (!cart.add(product)) {
                  AppToast.info(context
                      .t('stock_limit', {'n': context.nf(product.stock)}));
                  return;
                }
                AppToast.show(
                  title: context.t('added_to_cart'),
                  message: product.name(context.isAr),
                  type: ToastType.success,
                  duration: const Duration(milliseconds: 1700),
                  onTap: () => Navigator.of(context).pushNamed(Routes.cart),
                );
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: AppColors.softShadow(AppColors.primary, .35),
                ),
                child: const Icon(Icons.add_shopping_cart_rounded,
                    color: Colors.white, size: 21),
              ),
            )
          : _CardCounter(
              key: const ValueKey('step'),
              qty: qty,
              onInc: () {
                if (product.hasPackChoice) {
                  showPackSheet(context, product);
                  return;
                }
                if (!cart.increment(lineKey())) {
                  AppToast.info(context
                      .t('stock_limit', {'n': context.nf(product.stock)}));
                }
              },
              onDec: () {
                // several weights/packs in the cart: let the customer pick which
                if (cart.lineCountOfProduct(product.id) > 1) {
                  showPackSheet(context, product);
                } else {
                  cart.decrement(lineKey());
                }
              },
            ),
    );
  }
}

/// Text of a cart line choice: "2 kg", "Carton (12)", or the normal unit.
extension ProductPackLabel on Product {
  String packLabel(BuildContext context, double? option) {
    final isAr = context.isAr;
    if (weighted) return '${context.nf(option ?? 1)} ${isAr ? 'كجم' : 'kg'}';
    if (option == null || option <= 1) return unit(isAr);
    for (final pk in packs) {
      if (pk.value == option) {
        return '${pk.label(isAr)} (${context.nf(option)})';
      }
    }
    return '× ${context.nf(option)}';
  }
}

/// "+" for an offer package that turns into a  [ - ] n [ + ]  counter once the
/// package is in the cart (same look as the product cards).
class BundleCartControl extends StatelessWidget {
  const BundleCartControl(this.bundle, {super.key});
  final Bundle bundle;

  @override
  Widget build(BuildContext context) {
    final qty =
        context.select<CartController, int>((c) => c.bundleQty(bundle.id));
    final cart = context.read<CartController>();
    void maxToast() => AppToast.info(
        context.t('bundle_max_reached', {'n': context.nf(kMaxBundleQty)}));
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (c, a) => ScaleTransition(
          scale: a, child: FadeTransition(opacity: a, child: c)),
      child: qty == 0
          ? Pressable(
              key: const ValueKey('add'),
              haptic: true,
              onTap: () {
                if (!cart.incrementBundle(bundle.id)) {
                  maxToast();
                  return;
                }
                AppToast.show(
                  title: context.t('added_to_cart'),
                  message: bundle.name(context.isAr),
                  type: ToastType.success,
                  duration: const Duration(milliseconds: 1700),
                  onTap: () => Navigator.of(context).pushNamed(Routes.cart),
                );
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(bundle.color, Colors.white, .12)!,
                      Color.lerp(bundle.color, Colors.black, .22)!
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: AppColors.softShadow(bundle.color, .35),
                ),
                child: const Icon(Icons.add_shopping_cart_rounded,
                    color: Colors.white, size: 21),
              ),
            )
          : _CardCounter(
              key: const ValueKey('step'),
              color: bundle.color,
              qty: qty,
              onInc: () {
                if (!cart.incrementBundle(bundle.id)) maxToast();
              },
              onDec: () => cart.decrementBundle(bundle.id),
            ),
    );
  }
}

/// Bottom sheet: "how much do you want?"  (1 / 2 / 3 kg, bottle / carton ...)
/// with the counter instead of an "add" button. Every change goes straight to
/// the cart.
Future<void> showPackSheet(BuildContext context, Product product) =>
    showAppSheet(context, (c) => _PackSheet(product));

class _PackSheet extends StatefulWidget {
  const _PackSheet(this.product);
  final Product product;
  @override
  State<_PackSheet> createState() => _PackSheetState();
}

class _PackSheetState extends State<_PackSheet> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    // open on the pack that is already in the cart (if any)
    final p = widget.product;
    final cart = context.read<CartController>();
    final k = cart.firstKeyOfProduct(p.id);
    final l = k == null ? null : cart.lineByKey(k);
    if (l != null) {
      final idx =
          p.packs.indexWhere((x) => p.optionOf(x) == p.normOption(l.option));
      if (idx >= 0) _i = idx;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isAr = context.isAr;
    final packs = p.packs;
    final pk = packs[_i];
    final opt = p.optionOf(pk);
    final qty =
        context.select<CartController, int>((c) => c.qtyOf(p.id, option: opt));
    final cart = context.read<CartController>();
    final price = p.price * pk.value;

    String packText(PackOption x) => p.weighted
        ? '${context.nf(x.value)} ${isAr ? 'كجم' : 'kg'}'
        : x.label(isAr);

    String sub;
    if (p.weighted) {
      sub = context.t('price_per_kg', {'p': context.money(p.price)});
    } else if (pk.value > 1) {
      final pcs = context.t('pack_pieces', {'n': context.nf(pk.value)});
      sub = '${pk.label(isAr)} = $pcs';
    } else {
      sub = p.unit(isAr);
    }

    void setQty(int n) {
      final ok = cart.setProductQty(p, n < 0 ? 0 : n, option: opt);
      if (!ok) {
        AppToast.info(context.t('stock_limit', {'n': context.nf(p.stock)}));
      }
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 10, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
                color: AppColors.line, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(height: 16),
          Row(children: [
            ProductThumb(productId: p.id, size: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name(isAr),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            height: 1.3)),
                    Text(sub,
                        style: const TextStyle(
                            color: AppColors.gray, fontSize: 12.5)),
                  ]),
            ),
            Pressable(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                    color: AppColors.bg, shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, size: 20),
              ),
            ),
          ]),
          const SizedBox(height: 18),
          // pack selector
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: AppColors.bg, borderRadius: BorderRadius.circular(34)),
            child: Row(children: [
              for (final (i, x) in packs.indexed)
                Expanded(
                  child: Pressable(
                    haptic: true,
                    onTap: () => setState(() => _i = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: i == _i ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: i == _i
                            ? AppColors.softShadow(AppColors.primary, .3)
                            : null,
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(packText(x),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                color:
                                    i == _i ? Colors.white : AppColors.gray)),
                        if (!p.weighted && x.value > 1)
                          Text(
                              context
                                  .t('pack_pieces', {'n': context.nf(x.value)}),
                              style: TextStyle(
                                  fontSize: 11,
                                  color: i == _i
                                      ? Colors.white70
                                      : AppColors.gray)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(context.money(price),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 26,
                        color: AppColors.primary)),
                if (p.hasDiscount) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(context.money(p.oldPrice! * pk.value),
                        style: const TextStyle(
                            color: AppColors.gray,
                            decoration: TextDecoration.lineThrough,
                            fontSize: 13)),
                  ),
                ],
              ]),
              if (!p.weighted && pk.value > 1)
                Text(
                    context.t('per_piece_price', {'p': context.money(p.price)}),
                    style:
                        const TextStyle(color: AppColors.gray, fontSize: 12.5)),
            ]),
          ),
          const SizedBox(height: 18),
          // the counter replaces the "add to cart" button
          AppCounter(
            qty: qty,
            onInc: () => setQty(qty + 1),
            onDec: () {
              if (qty > 0) setQty(qty - 1);
            },
          ),
          const SizedBox(height: 10),
          Text(context.t('qty_hint'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
        ]),
      ),
    );
  }
}

/// Compact gradient counter used on product cards:  [ - ]  n  [ + ]
/// Same look as the big [AppCounter] so the app feels consistent.
class _CardCounter extends StatelessWidget {
  const _CardCounter(
      {super.key,
      required this.qty,
      required this.onInc,
      required this.onDec,
      this.color});
  final int qty;
  final VoidCallback onInc, onDec;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    Widget round(IconData i, VoidCallback f, {required bool solid}) =>
        Pressable(
          haptic: true,
          scale: .8,
          onTap: f,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: solid ? Colors.white : Colors.white.withValues(alpha: .22),
              shape: BoxShape.circle,
            ),
            child: Icon(i,
                size: 18,
                color: solid ? (color ?? AppColors.primary) : Colors.white),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: color == null
              ? const [AppColors.primaryLight, AppColors.primary]
              : [
                  Color.lerp(color!, Colors.white, .12)!,
                  Color.lerp(color!, Colors.black, .22)!
                ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppColors.softShadow(color ?? AppColors.primary, .35),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        round(qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            onDec,
            solid: false),
        SizedBox(
          width: 28,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (c, a) => ScaleTransition(
              scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
              child: FadeTransition(opacity: a, child: c),
            ),
            child: Text(context.nf(qty),
                key: ValueKey(qty),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15)),
          ),
        ),
        round(Icons.add_rounded, onInc, solid: true),
      ]),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText(this.price,
      {super.key, this.old, this.size = 16, this.color = AppColors.plum});
  final double price;
  final double? old;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          context.money(price),
          style: TextStyle(
              fontWeight: FontWeight.w900, fontSize: size, color: color),
        ),
        if (old != null && old! > price) ...[
          const SizedBox(width: 6),
          Text(
            context.money(old!),
            style: TextStyle(
              fontSize: size * .66,
              color: AppColors.gray,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}

/// Small pill on the product card: how many of this product are in the cart.
/// Hidden when there are none.
class _InCartBadge extends StatelessWidget {
  const _InCartBadge(this.productId);
  final String productId;

  @override
  Widget build(BuildContext context) {
    final qty = context
        .select<CartController, int>((c) => c.totalQtyOfProduct(productId));
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
      child: qty == 0
          ? const SizedBox.shrink(key: ValueKey('none'))
          : Container(
              key: ValueKey(qty),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.softShadow(AppColors.primary, .3),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.shopping_cart_rounded,
                    size: 13, color: Colors.white),
                const SizedBox(width: 4),
                Text(context.nf(qty),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12)),
              ]),
            ),
    );
  }
}

/// Grid product card (hero image, favourite, tag, price, add-to-cart).
class ProductCard extends StatelessWidget {
  const ProductCard(this.product,
      {super.key, required this.heroPrefix, this.index = 0});
  final Product product;
  final String heroPrefix;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tag = productTagPill(context, product);
    final isAr = context.isAr;
    final hero = '${heroPrefix}_${product.id}';
    return Pressable(
      scale: .97,
      onTap: () => Navigator.of(context)
          .pushNamed(Routes.product, arguments: ProductArgs(product.id, hero)),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 118,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: hero,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: ProductImage(product),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: FavoriteButton(product.id, size: 32)),
                  if (tag != null)
                    PositionedDirectional(top: 8, end: 6, child: tag),
                  PositionedDirectional(
                      bottom: 6, end: 6, child: _InCartBadge(product.id)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.name(isAr),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13.5, height: 1.3),
            ),
            const SizedBox(height: 2),
            Text(product.unit(isAr),
                style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (product.hasDiscount)
                        Text(
                          context.money(product.oldPrice!),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.gray,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          context.money(product.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: AppColors.plum,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AddToCartControl(product),
              ],
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 40 * (index % 8)))
        .fadeIn(duration: 350.ms)
        .slideY(begin: .12, end: 0, curve: Curves.easeOutCubic);
  }
}

/// Responsive product grid as a sliver.
class ProductSliverGrid extends StatelessWidget {
  const ProductSliverGrid(
      {super.key, required this.products, required this.heroPrefix});
  final List<Product> products;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        mainAxisExtent: 268,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      delegate: SliverChildBuilderDelegate(
        (c, i) => ProductCard(products[i], heroPrefix: heroPrefix, index: i),
        childCount: products.length,
      ),
    );
  }
}
