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
import '../catalog/presentation/product_page.dart' show listIcon;
import '../catalog/presentation/product_widgets.dart';
import '../subscriptions/subscriptions_controller.dart';
import 'lists_controller.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lc = context.watch<ListsController>();
    final catalog = context.read<CatalogRepository>();
    final totalItems = lc.lists.fold(0, (a, l) => a + l.items.length);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Column(children: [
        AppHeader(
          title: context.t('shopping_lists'),
          subtitle: context.t('lists_sub'),
          actions: const [CartButton()],
          bottom: HeaderStrip(
            child: Row(children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.amber, shape: BoxShape.circle),
                child: Text(context.nf(lc.lists.length), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.t('your_smart_lists'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  Text(context.t('total_items_saved', {'n': context.nf(totalItems)}),
                      style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 11.5)),
                ]),
              ),
              Pressable(
                onTap: () => _editList(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                    Text(context.t('new_list'),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 12.5)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        Expanded(
          child: lc.lists.isEmpty
              ? EmptyState(
                  icon: Icons.playlist_add_check_rounded,
                  title: context.t('no_lists'),
                  message: context.t('no_lists_sub'),
                  actionLabel: context.t('create_list'),
                  onAction: () => _editList(context),
                )
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 110 + bottom),
                  children: [
                    for (final (i, l) in lc.lists.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ListCard(list: l, catalog: catalog),
                      ).animate(delay: (70 * i).ms).fadeIn(duration: 350.ms).slideY(begin: .08, end: 0),
                  ],
                ),
        ),
      ]),
      floatingActionButton: lc.lists.isEmpty
          ? null
          : Pressable(
              onTap: () => _editList(context),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primaryDark]),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: AppColors.softShadow(AppColors.primary, .45),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.add_rounded, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(context.t('new_list'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
    );
  }
}

Future<void> _editList(BuildContext context, {ShopList? list}) {
  final lc = context.read<ListsController>();
  final name = TextEditingController(text: list?.name ?? '');
  var icon = list?.iconKey ?? 'basket';
  return showAppSheet(
    context,
    (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SheetHandle(),
            Text(context.t(list == null ? 'new_list' : 'rename_list'),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
            const SizedBox(height: 16),
            TextField(controller: name, autofocus: true, decoration: InputDecoration(hintText: context.t('list_name_hint'))),
            const SizedBox(height: 16),
            Text(context.t('list_icon'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 10),
            Row(children: [
              for (final k in const ['basket', 'breakfast', 'party', 'health', 'baby'])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: Pressable(
                    onTap: () => set(() => icon = k),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: icon == k ? AppColors.primary : AppColors.grayLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(listIcon(k), color: icon == k ? Colors.white : AppColors.gray),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 20),
            PrimaryButton(
              label: context.t('save'),
              onTap: () {
                final n = name.text.trim();
                if (n.isEmpty) return;
                if (list == null) {
                  lc.create(n, icon);
                } else {
                  lc.rename(list.id, n);
                  list.iconKey = icon;
                }
                Navigator.pop(c);
                AppToast.success(context.t('list_saved'), n);
              },
            ),
          ]),
        ),
      ),
    ),
  );
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.catalog});
  final ShopList list;
  final CatalogRepository catalog;

  @override
  Widget build(BuildContext context) {
    final lc = context.read<ListsController>();
    final subs = context.watch<SubscriptionsController>();
    final sub = subs.items.where((s) => s.listId == list.id).firstOrNull;
    final isAr = context.isAr;
    final products = {for (final i in list.items) i.productId: catalog.byId(i.productId)};
    final selected = list.items.where((i) => i.checked && products[i.productId] != null).toList();
    final selTotal = selected.fold(0.0, (a, i) => a + products[i.productId]!.price * i.qty);
    final allTotal = list.items.fold(0.0, (a, i) => a + (products[i.productId]?.price ?? 0) * i.qty);
    final allChecked = list.items.isNotEmpty && list.items.every((i) => i.checked);

    return AppCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: AppColors.pinkSoft, borderRadius: BorderRadius.circular(18)),
            child: Icon(listIcon(list.iconKey), color: AppColors.primary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(list.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              Text('${context.nf(list.items.length)} ${context.t('product')} · ${context.money(allTotal)}',
                  style: const TextStyle(color: AppColors.gray, fontSize: 12)),
            ]),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded, color: AppColors.gray),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            onSelected: (v) async {
              if (v == 'rename') {
                _editList(context, list: list);
              } else if (v == 'sub') {
                _subscribeSheet(context, list);
              } else if (v == 'delete') {
                final ok = await confirmDialog(context,
                    title: context.t('delete_list'),
                    message: context.t('delete_list_confirm', {'n': list.name}),
                    confirmLabel: context.t('delete'),
                    cancelLabel: context.t('cancel'),
                    danger: true);
                if (ok) lc.delete(list.id);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(context.t('rename_list'))),
              PopupMenuItem(value: 'sub', child: Text(context.t('make_recurring'))),
              PopupMenuItem(value: 'delete', child: Text(context.t('delete'), style: const TextStyle(color: AppColors.danger))),
            ],
          ),
        ]),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Pill(
              '${context.t(sub.frequency == 'weekly' ? 'weekly' : 'monthly')} · ${context.t(sub.active ? 'active' : 'paused')}',
              bg: sub.active ? AppColors.tealSoft : AppColors.grayLight,
              fg: sub.active ? AppColors.teal : AppColors.gray,
              icon: Icons.autorenew_rounded,
            ),
          ),
        if (list.items.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (c, i) => ProductThumb(productId: list.items[i].productId, size: 56),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
            child: Column(children: [
              Row(children: [
                Pressable(
                  onTap: () => lc.setAllChecked(list.id, !allChecked),
                  child: _Check(checked: allChecked),
                ),
                const SizedBox(width: 10),
                Text(context.t('select_all_n', {'n': context.nf(list.items.length)}),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                const Spacer(),
                Text('${context.t('total')}: ', style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                Text(context.money(selTotal), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.plum)),
              ]),
              const Divider(height: 22),
              for (final it in list.items)
                if (products[it.productId] != null)
                  _ItemRow(list: list, item: it, product: products[it.productId]!, isAr: isAr),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: PrimaryButton(
                    height: 48,
                    label: context.t('add_selected_n', {'n': context.nf(selected.length)}),
                    icon: Icons.shopping_bag_outlined,
                    onTap: selected.isEmpty
                        ? null
                        : () {
                            final cart = context.read<CartController>();
                            for (final i in selected) {
                              cart.add(products[i.productId]!, qty: i.qty);
                            }
                            AppToast.show(
                              title: context.t('added_to_cart'),
                              message: context.t('n_items', {'n': context.nf(selected.length)}),
                              type: ToastType.success,
                              onTap: () => Navigator.of(context).pushNamed(Routes.cart),
                            );
                          },
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => _AddToListSearch(listId: list.id))),
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(color: AppColors.pinkSoft, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.add_rounded, color: AppColors.primary),
                  ),
                ),
              ]),
            ]),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: PrimaryButton(
              height: 48,
              label: context.t('add_products'),
              icon: Icons.add_rounded,
              outlined: true,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => _AddToListSearch(listId: list.id))),
            ),
          ),
      ]),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.checked});
  final bool checked;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: checked ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: checked ? AppColors.primary : AppColors.gray, width: 1.6),
        ),
        child: checked ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
      );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.list, required this.item, required this.product, required this.isAr});
  final ShopList list;
  final ListItem item;
  final Product product;
  final bool isAr;
  @override
  Widget build(BuildContext context) {
    final lc = context.read<ListsController>();
    return Dismissible(
      key: ValueKey('${list.id}_${item.productId}'),
      onDismissed: (_) => lc.removeProduct(list.id, item.productId),
      background: Container(
        color: AppColors.danger.withValues(alpha: .1),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Pressable(onTap: () => lc.toggleChecked(list.id, item.productId), child: _Check(checked: item.checked)),
          const SizedBox(width: 10),
          ProductThumb(productId: product.id, size: 44, radius: 14),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name(isAr), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(context.money(product.price * item.qty), style: const TextStyle(color: AppColors.plum, fontWeight: FontWeight.w900, fontSize: 12.5)),
            ]),
          ),
          QtyStepper(
            qty: item.qty,
            height: 34,
            compact: true,
            onInc: () => lc.setQty(list.id, item.productId, item.qty + 1),
            onDec: () => item.qty <= 1 ? lc.removeProduct(list.id, item.productId) : lc.setQty(list.id, item.productId, item.qty - 1),
          ),
        ]),
      ),
    );
  }
}

void _subscribeSheet(BuildContext context, ShopList list) {
  final subs = context.read<SubscriptionsController>();
  showAppSheet(
    context,
    (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetHandle(),
          Text(context.t('make_recurring'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
          const SizedBox(height: 4),
          Text(context.t('make_recurring_sub', {'n': list.name}), style: const TextStyle(color: AppColors.gray, height: 1.5)),
          const SizedBox(height: 18),
          for (final f in const ['weekly', 'monthly'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                radius: 22,
                border: Border.all(color: AppColors.line),
                onTap: () {
                  subs.add(list.id, f);
                  Navigator.pop(c);
                  AppToast.success(context.t('sub_created'), context.t(f));
                },
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.autorenew_rounded, color: AppColors.teal),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(context.t(f), style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(context.t('${f}_sub'), style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                    ]),
                  ),
                  Icon(context.chevron, color: AppColors.gray),
                ]),
              ),
            ),
        ]),
      ),
    ),
  );
}

/// Pick products to put into a list (reuses the search results).
class _AddToListSearch extends StatefulWidget {
  const _AddToListSearch({required this.listId});
  final String listId;
  @override
  State<_AddToListSearch> createState() => _AddToListSearchState();
}

class _AddToListSearchState extends State<_AddToListSearch> {
  final _c = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final lc = context.watch<ListsController>();
    final list = lc.byId(widget.listId);
    final res = _q.trim().isEmpty ? catalog.bestSellers : catalog.search(_q);
    final isAr = context.isAr;
    return Scaffold(
      body: Column(children: [
        AppHeader(
          title: context.t('add_products'),
          subtitle: list?.name,
          bottom: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _c,
                  onChanged: (v) => setState(() => _q = v),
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
              const Icon(Icons.search_rounded, color: AppColors.primary),
            ]),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 30 + MediaQuery.paddingOf(context).bottom),
            itemCount: res.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (c, i) {
              final p = res[i];
              final inList = list?.items.any((e) => e.productId == p.id) ?? false;
              return AppCard(
                radius: 22,
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  ProductThumb(productId: p.id, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name(isAr), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${p.unit(isAr)} · ${context.money(p.price)}', style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                    ]),
                  ),
                  Pressable(
                    haptic: true,
                    onTap: () {
                      if (inList) {
                        lc.removeProduct(widget.listId, p.id);
                      } else {
                        lc.addProduct(widget.listId, p.id);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: inList ? AppColors.teal : AppColors.pinkSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(inList ? Icons.check_rounded : Icons.add_rounded, color: inList ? Colors.white : AppColors.primary),
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }
}
