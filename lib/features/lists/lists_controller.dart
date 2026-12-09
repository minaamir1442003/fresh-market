import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';

class ListItem {
  ListItem({required this.productId, this.qty = 1, this.checked = true});
  final String productId;
  int qty;
  bool checked;
  Map<String, dynamic> toJson() => {'p': productId, 'q': qty, 'c': checked};
  factory ListItem.fromJson(Map<String, dynamic> j) =>
      ListItem(productId: j['p'] as String, qty: j['q'] as int, checked: j['c'] as bool? ?? true);
}

class ShopList {
  ShopList({required this.id, required this.name, required this.iconKey, List<ListItem>? items})
      : items = items ?? [];
  final String id;
  String name;
  String iconKey; // basket | breakfast | party | health | baby
  final List<ListItem> items;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'icon': iconKey, 'items': items.map((e) => e.toJson()).toList()};
  factory ShopList.fromJson(Map<String, dynamic> j) => ShopList(
        id: j['id'] as String,
        name: j['name'] as String,
        iconKey: j['icon'] as String? ?? 'basket',
        items: ((j['items'] as List?) ?? [])
            .map((e) => ListItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class ListsController extends ChangeNotifier {
  ListsController(this._s);
  final StorageService _s;

  List<ShopList> lists = [];

  void load() {
    lists = _s.readList('lists').map(ShopList.fromJson).toList();
    notifyListeners();
  }

  void _commit() {
    _s.writeJson('lists', lists.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  ShopList? byId(String id) {
    for (final l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  ShopList create(String name, String iconKey) {
    final l = ShopList(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, iconKey: iconKey);
    lists.add(l);
    _commit();
    return l;
  }

  void rename(String id, String name) {
    byId(id)?.name = name;
    _commit();
  }

  void delete(String id) {
    lists.removeWhere((e) => e.id == id);
    _commit();
  }

  /// Returns false if the product was already in the list.
  bool addProduct(String listId, String productId, {int qty = 1}) {
    final l = byId(listId);
    if (l == null) return false;
    for (final i in l.items) {
      if (i.productId == productId) {
        i.qty += qty;
        _commit();
        return false;
      }
    }
    l.items.add(ListItem(productId: productId, qty: qty));
    _commit();
    return true;
  }

  void removeProduct(String listId, String productId) {
    byId(listId)?.items.removeWhere((e) => e.productId == productId);
    _commit();
  }

  void setQty(String listId, String productId, int qty) {
    final l = byId(listId);
    if (l == null) return;
    for (final i in l.items) {
      if (i.productId == productId) i.qty = qty.clamp(1, 99);
    }
    _commit();
  }

  void toggleChecked(String listId, String productId) {
    final l = byId(listId);
    if (l == null) return;
    for (final i in l.items) {
      if (i.productId == productId) i.checked = !i.checked;
    }
    _commit();
  }

  void setAllChecked(String listId, bool v) {
    final l = byId(listId);
    if (l == null) return;
    for (final i in l.items) {
      i.checked = v;
    }
    _commit();
  }

  void seedDemo() {
    if (lists.isNotEmpty) return;
    lists = [
      ShopList(id: 'seed_month', name: 'بقالة الشهر', iconKey: 'basket', items: [
        ListItem(productId: 'rice_5kg'),
        ListItem(productId: 'oil_crystal'),
        ListItem(productId: 'chicken_whole'),
        ListItem(productId: 'penne', qty: 3),
        ListItem(productId: 'sugar', qty: 2),
        ListItem(productId: 'tea_alarousa'),
      ]),
      ShopList(id: 'seed_breakfast', name: 'فطار الأسبوع', iconKey: 'breakfast', items: [
        ListItem(productId: 'eggs_white_30'),
        ListItem(productId: 'milk_juhayna', qty: 2),
        ListItem(productId: 'fino', qty: 2),
        ListItem(productId: 'white_cheese'),
        ListItem(productId: 'banana'),
      ]),
    ];
    _commit();
  }
}
