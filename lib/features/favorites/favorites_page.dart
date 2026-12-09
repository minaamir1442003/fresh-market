import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import '../cart/presentation/cart_controller.dart';
import '../cart/presentation/cart_widgets.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';
import 'favorites_controller.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});
  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _cat = 'all';

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesController>();
    final catalog = context.read<CatalogRepository>();
    final all = favs.ids.map(catalog.byId).whereType<Product>().toList();
    final catIds = all.map((p) => p.category).toSet().toList();
    if (_cat != 'all' && !catIds.contains(_cat)) _cat = 'all';
    final list = _cat == 'all' ? all : all.where((p) => p.category == _cat).toList();

    return Scaffold(
      body: Column(children: [
        AppHeader(
          title: context.t('favorites'),
          subtitle: context.t('favorites_sub'),
          actions: const [CartButton()],
          bottom: HeaderStrip(
            child: Row(children: [
              const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('n_fav_items', {'n': context.nf(all.length)}),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              if (all.isNotEmpty)
                Pressable(
                  haptic: true,
                  onTap: () {
                    final cart = context.read<CartController>();
                    for (final p in list) {
                      cart.add(p);
                    }
                    AppToast.success(context.t('added_all'), context.t('n_items', {'n': context.nf(list.length)}));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Text(context.t('add_all_to_cart'),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 12)),
                  ),
                ),
            ]),
          ),
        ),
        if (all.isEmpty)
          Expanded(
            child: EmptyState(
              icon: Icons.favorite_border_rounded,
              title: context.t('no_favorites'),
              message: context.t('no_favorites_sub'),
              actionLabel: context.t('browse_products'),
              onAction: () => Navigator.of(context).pop(),
            ),
          )
        else ...[
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _chip(context.t('all_n', {'n': context.nf(all.length)}), _cat == 'all', () => setState(() => _cat = 'all')),
                for (final id in catIds)
                  _chip(
                    '${catalog.categoryById(id)?.name(context.isAr)} (${context.nf(all.where((p) => p.category == id).length)})',
                    _cat == id,
                    () => setState(() => _cat = id),
                  ),
              ],
            ),
          ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 40 + MediaQuery.paddingOf(context).bottom),
                  sliver: ProductSliverGrid(products: list, heroPrefix: 'fav'),
                ),
              ],
            ),
          ),
        ],
      ]),
    );
  }

  Widget _chip(String l, bool sel, VoidCallback f) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Pressable(
          onTap: f,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: sel ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: sel ? AppColors.primary : AppColors.line),
            ),
            child: Text(l, style: TextStyle(color: sel ? Colors.white : AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12.5)),
          ),
        ),
      );
}
