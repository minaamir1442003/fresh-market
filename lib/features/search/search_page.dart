import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/asset_image.dart';
import '../../core/widgets/common.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_widgets.dart';
import 'search_controller.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial});
  final String? initial;
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _c = TextEditingController();
  final _f = FocusNode();
  String _q = '';

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _c.text = widget.initial!;
      _q = widget.initial!;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _f.requestFocus());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _f.dispose();
    super.dispose();
  }

  void _set(String v) {
    _c.text = v;
    _c.selection = TextSelection.collapsed(offset: v.length);
    setState(() => _q = v);
    context.read<RecentSearchController>().add(v);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final results = _q.trim().isEmpty ? <Product>[] : catalog.search(_q);
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: '',
            radius: 30,
            titleWidget: Hero(
              tag: 'search_bar',
              child: Material(
                color: Colors.transparent,
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                  child: Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _c,
                        focusNode: _f,
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => setState(() => _q = v),
                        onSubmitted: (v) => context.read<RecentSearchController>().add(v),
                        decoration: InputDecoration(
                          hintText: context.t('search_hint'),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_q.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() {
                          _c.clear();
                          _q = '';
                        }),
                        child: const Icon(Icons.close_rounded, color: AppColors.gray, size: 20),
                      )
                    else
                      const Icon(Icons.search_rounded, color: AppColors.primary),
                  ]),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _q.trim().isEmpty
                  ? _Discover(onPick: _set, catalog: catalog)
                  : results.isEmpty
                      ? EmptyState(
                          key: const ValueKey('empty'),
                          icon: Icons.search_off_rounded,
                          title: context.t('no_results'),
                          message: context.t('no_results_sub'),
                        )
                      : CustomScrollView(
                          key: const ValueKey('res'),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                                child: Text(context.t('results_n', {'n': context.nf(results.length)}),
                                    style: const TextStyle(color: AppColors.gray, fontWeight: FontWeight.w700)),
                              ),
                            ),
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(16, 12, 16, 40 + MediaQuery.paddingOf(context).bottom),
                              sliver: ProductSliverGrid(products: results, heroPrefix: 'search'),
                            ),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Discover extends StatelessWidget {
  const _Discover({required this.onPick, required this.catalog});
  final ValueChanged<String> onPick;
  final CatalogRepository catalog;

  @override
  Widget build(BuildContext context) {
    final recents = context.watch<RecentSearchController>();
    final popular = catalog.trending.take(6).toList();
    final cats = catalog.categories.take(3).toList();
    return ListView(
      key: const ValueKey('discover'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        if (recents.recents.isNotEmpty) ...[
          Row(children: [
            const Icon(Icons.history_rounded, color: AppColors.primary, size: 19),
            const SizedBox(width: 6),
            Text(context.t('recent_searches'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const Spacer(),
            Pressable(
              onTap: recents.clear,
              child: Text(context.t('clear_history'),
                  style: const TextStyle(color: AppColors.gray, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in recents.recents)
                Pressable(
                  onTap: () => onPick(r),
                  child: Container(
                    padding: const EdgeInsetsDirectional.only(start: 14, end: 8, top: 8, bottom: 8),
                    decoration: BoxDecoration(color: AppColors.grayLight, borderRadius: BorderRadius.circular(18)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(r, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => recents.remove(r),
                        child: const Icon(Icons.close_rounded, size: 16, color: AppColors.gray),
                      ),
                    ]),
                  ),
                ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 26),
        ],
        Row(children: [
          const Icon(Icons.trending_up_rounded, color: AppColors.amber, size: 20),
          const SizedBox(width: 6),
          Text(context.t('most_searched'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < popular.length; i++)
              Pressable(
                onTap: () => onPick(popular[i].name(context.isAr)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: i == 0 ? AppColors.pinkSoft : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: i == 0 ? AppColors.primary.withValues(alpha: .4) : AppColors.line),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (i == 0) ...[
                      const Icon(Icons.bolt_rounded, size: 15, color: AppColors.primary),
                      const SizedBox(width: 4),
                    ],
                    Text(popular[i].name(context.isAr),
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: i == 0 ? AppColors.primary : AppColors.ink)),
                  ]),
                ),
              ).animate(delay: (50 * i).ms).fadeIn().scale(begin: const Offset(.9, .9)),
          ],
        ),
        const SizedBox(height: 26),
        Row(children: [
          const Icon(Icons.grid_view_rounded, color: AppColors.primary, size: 19),
          const SizedBox(width: 6),
          Text(context.t('browse_fav_cats'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final c in cats)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Pressable(
                    onTap: () => Navigator.of(context).pushNamed(Routes.category, arguments: c.id),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Column(children: [
                        SizedBox(
                          height: 64,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              width: double.infinity,
                              child: AssetImageBox(
                                path: c.image,
                                fallbackIcon: c.icon,
                                fallbackColor: c.color,
                                fallbackTint: c.tint,
                                iconSize: 30,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(c.name(context.isAr),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        Text('${context.nf(catalog.byCategory(c.id).length)} ${context.t('product')}',
                            style: const TextStyle(color: AppColors.gray, fontSize: 10.5)),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
