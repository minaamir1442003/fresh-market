import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/asset_image.dart';
import '../../core/widgets/common.dart';
import '../cart/presentation/cart_widgets.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';
import '../home/nav_controller.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final cats = catalog.categories;
    final trending = catalog.trending.take(4).toList();
    return Column(
      children: [
        AppHeader(
          title: context.t('nav_categories'),
          subtitle: context.t('all_in_one_place'),
          showBack: false,
          leading: const CartButton(),
          bottom: Pressable(
            onTap: () => Navigator.of(context).pushNamed(Routes.search),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(children: [
                const Icon(Icons.search_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(context.t('search_category_hint'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: AppColors.gray, fontSize: 13)),
                ),
              ]),
            ),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.plumGradient,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.percent_rounded,
                            color: AppColors.amber, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Pill(context.t('limited_offer'),
                                  bg: AppColors.amber,
                                  fg: AppColors.ink,
                                  size: 10),
                              const SizedBox(height: 6),
                              Text(context.t('first_order_10'),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16)),
                              const SizedBox(height: 2),
                              Text.rich(
                                  TextSpan(children: [
                                    TextSpan(text: '${context.t('use_code')} '),
                                    const TextSpan(
                                        text: 'FRESH10',
                                        style: TextStyle(
                                            color: AppColors.amber,
                                            fontWeight: FontWeight.w900)),
                                  ]),
                                  style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: .85),
                                      fontSize: 12)),
                            ]),
                      ),
                    ]),
                  ),
                ).animate().fadeIn(duration: 350.ms).slideY(begin: .1, end: 0),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(children: [
                    const Icon(Icons.trending_up_rounded,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 6),
                    Text(context.t('trending_now'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 15)),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: trending.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (c, i) => Pressable(
                      onTap: () => Navigator.of(context).pushNamed(
                          Routes.search,
                          arguments: trending[i].name(context.isAr)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == 0 ? AppColors.pinkSoft : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: i == 0
                                  ? AppColors.primary.withValues(alpha: .4)
                                  : AppColors.line),
                        ),
                        child: Text(trending[i].name(context.isAr),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: i == 0
                                    ? AppColors.primary
                                    : AppColors.ink)),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionTitle(
                  context.t('all_main_cats', {'n': context.nf(cats.length)}),
                  trailing: Pill('+${context.nf(1200)} ${context.t('item')}',
                      bg: AppColors.pinkSoft, fg: AppColors.primary),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: 196,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (c, i) => _CategoryCard(cats[i],
                        index: i, count: catalog.byCategory(cats[i].id).length),
                    childCount: cats.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
                  child: Pressable(
                    onTap: () => context.read<NavController>().go(2),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [
                          AppColors.primary,
                          AppColors.primaryLight
                        ]),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: AppColors.softShadow(AppColors.primary, .3),
                      ),
                      child: Row(children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(18))),
                          child: const Icon(Icons.percent_rounded,
                              color: AppColors.primary, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.t('weekly_offers'),
                                    style: const TextStyle(
                                        color: AppColors.amber,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800)),
                                Text(context.t('browse_exclusive'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900)),
                                Text(context.t('over_30_special'),
                                    style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: .85),
                                        fontSize: 11.5)),
                              ]),
                        ),
                        Icon(
                            context.isAr
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            color: Colors.white),
                      ]),
                    ),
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard(this.cat, {required this.index, required this.count});
  final Category cat;
  final int index;
  final int count;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: .97,
      onTap: () =>
          Navigator.of(context).pushNamed(Routes.category, arguments: cat.id),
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
            Expanded(
              child: Hero(
                tag: 'cat_${cat.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: AssetImageBox(
                      path: cat.image,
                      fit: BoxFit.cover,
                      fallbackIcon: cat.icon,
                      fallbackColor: cat.color,
                      fallbackTint: cat.tint,
                      iconSize: 46,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(cat.name(context.isAr),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 14.5)),
            const SizedBox(height: 2),
            Row(children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                    color: AppColors.pinkSoft, shape: BoxShape.circle),
                child: Icon(
                    context.isAr
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    size: 13,
                    color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Text('${context.nf(count)} ${context.t('product')}',
                  style:
                      const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            ]),
          ],
        ),
      ),
    )
        .animate(delay: (45 * index).ms)
        .fadeIn(duration: 350.ms)
        .slideY(begin: .12, end: 0, curve: Curves.easeOutCubic);
  }
}

/// Level 2: the sub-categories of one category (grid) + its most ordered products.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final cat = catalog.categoryById(categoryId);
    if (cat == null) return const Scaffold();
    final subs = catalog.subCategoriesOf(cat.id);
    final top = catalog.topOfCategory(cat.id);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: cat.name(context.isAr),
            subtitle:
                '${context.nf(catalog.byCategory(cat.id).length)} ${context.t('product')}',
            actions: [
              GlassButton(
                icon: Icons.search_rounded,
                onTap: () => Navigator.of(context).pushNamed(Routes.search),
              ),
              const CartButton(),
            ],
          ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                if (subs.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 150,
                        mainAxisExtent: 156,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (c, i) => _SubCategoryCard(subs[i], cat, index: i),
                        childCount: subs.length,
                      ),
                    ),
                  ),
                if (top.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionTitle(context.t('top_ordered'),
                        icon: Icons.local_offer_rounded),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 268,
                      child: ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: top.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (c, i) => SizedBox(
                          width: 172,
                          child: ProductCard(top[i],
                              heroPrefix: 'cattop', index: i),
                        ),
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(child: SizedBox(height: 120 + bottom)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubCategoryCard extends StatelessWidget {
  const _SubCategoryCard(this.sub, this.cat, {required this.index});
  final SubCategory sub;
  final Category cat;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: .96,
      onTap: () => Navigator.of(context)
          .pushNamed(Routes.subCategory, arguments: sub.id),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sub.name(context.isAr),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13, height: 1.25),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AssetImageBox(
                    path: sub.image,
                    fit: BoxFit.contain,
                    fallbackIcon: cat.icon,
                    fallbackColor: cat.color,
                    fallbackTint: cat.tint,
                    iconSize: 34,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: (35 * index).ms)
        .fadeIn(duration: 300.ms)
        .slideY(begin: .1, end: 0, curve: Curves.easeOutCubic);
  }
}
