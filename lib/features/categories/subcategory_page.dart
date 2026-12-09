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

enum _Sort { popular, priceLow, priceHigh }

/// Level 3: products of one sub-category, with a brand ("companies") filter row.
class SubCategoryPage extends StatefulWidget {
  const SubCategoryPage({super.key, required this.subCategoryId});
  final String subCategoryId;
  @override
  State<SubCategoryPage> createState() => _SubCategoryPageState();
}

class _SubCategoryPageState extends State<SubCategoryPage> {
  String? _brandId; // null = all brands
  _Sort _sort = _Sort.popular;
  bool _offersOnly = false;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final sub = catalog.subCategoryById(widget.subCategoryId);
    if (sub == null) return const Scaffold();
    final isAr = context.isAr;

    final all = catalog.bySubCategory(sub.id);
    final brands = catalog.brandsOf(sub.id);
    final showBrands = brands.length >= 2;

    var list = all.where((p) {
      if (_brandId != null && catalog.brandOf(p)?.id != _brandId) return false;
      if (_offersOnly && !p.hasDiscount) return false;
      return true;
    }).toList();
    switch (_sort) {
      case _Sort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.popular:
        list.sort((a, b) => b.reviews.compareTo(a.reviews));
    }

    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: sub.name(isAr),
            subtitle: catalog.categoryById(sub.categoryId)?.name(isAr),
            actions: [
              GlassButton(
                icon: Icons.search_rounded,
                onTap: () => Navigator.of(context).pushNamed(Routes.search),
              ),
              const CartButton(),
            ],
            bottom: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip(context.t('offers_only'), _offersOnly,
                      () => setState(() => _offersOnly = !_offersOnly)),
                  _chip(
                      context.t('sort_low'),
                      _sort == _Sort.priceLow,
                      () => setState(() => _sort = _sort == _Sort.priceLow
                          ? _Sort.popular
                          : _Sort.priceLow)),
                  _chip(
                      context.t('sort_high'),
                      _sort == _Sort.priceHigh,
                      () => setState(() => _sort = _sort == _Sort.priceHigh
                          ? _Sort.popular
                          : _Sort.priceHigh)),
                ],
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                if (showBrands) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                      child: Text(context.t('brands'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 17)),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 106,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _BrandItem(
                            label: context.t('all_brands'),
                            selected: _brandId == null,
                            onTap: () => setState(() => _brandId = null),
                          ),
                          for (final b in brands)
                            _BrandItem(
                              label: b.name(isAr),
                              imagePath: b.image,
                              selected: _brandId == b.id,
                              onTap: () => setState(() =>
                                  _brandId = _brandId == b.id ? null : b.id),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Text(
                      context
                          .t('products_found', {'n': context.nf(list.length)}),
                      style: const TextStyle(
                          color: AppColors.gray,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5),
                    ),
                  ),
                ),
                if (list.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: context.t('no_results')),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        16, 0, 16, 40 + MediaQuery.paddingOf(context).bottom),
                    sliver:
                        ProductSliverGrid(products: list, heroPrefix: 'sub'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: sel ? Colors.white : Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(label,
                style: TextStyle(
                    color: sel ? AppColors.primary : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5)),
          ),
        ),
      );
}

/// Round brand logo + name. With no [imagePath] it is the "All brands" bubble.
/// If the logo file is missing it shows the brand name inside the circle.
class _BrandItem extends StatelessWidget {
  const _BrandItem(
      {required this.label,
      required this.selected,
      required this.onTap,
      this.imagePath});
  final String label;
  final String? imagePath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = selected ? AppColors.primary : AppColors.line;
    Widget textInside(String t) => Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(t,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: selected ? AppColors.primary : AppColors.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    height: 1.25)),
          ),
        );
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Pressable(
        haptic: true,
        onTap: onTap,
        child: SizedBox(
          width: 74,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: selected && imagePath == null
                      ? AppColors.pinkTint
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: selected ? 2 : 1.2),
                ),
                child: ClipOval(
                  child: imagePath == null
                      ? textInside(label)
                      : Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            imagePath!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => textInside(label),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                      color: selected ? AppColors.primary : AppColors.gray)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}
