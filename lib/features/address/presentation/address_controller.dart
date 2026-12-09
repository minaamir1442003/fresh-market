import 'package:flutter/material.dart';

import '../domain/address.dart';

class AddressController extends ChangeNotifier {
  AddressController(this._repo);
  final AddressRepository _repo;

  List<Address> items = [];
  String? defaultId;

  bool get isEmpty => items.isEmpty;

  Address? get selected {
    if (items.isEmpty) return null;
    for (final a in items) {
      if (a.id == defaultId) return a;
    }
    return items.first;
  }

  void load() {
    items = _repo.load();
    defaultId = _repo.loadDefaultId();
    notifyListeners();
  }

  void _commit() {
    _repo.save(items, defaultId);
    notifyListeners();
  }

  Address add(Address a, {bool makeDefault = true}) {
    items.add(a);
    if (makeDefault || defaultId == null) defaultId = a.id;
    _commit();
    return a;
  }

  void update(Address a) {
    final i = items.indexWhere((e) => e.id == a.id);
    if (i >= 0) items[i] = a;
    _commit();
  }

  void remove(String id) {
    items.removeWhere((e) => e.id == id);
    if (defaultId == id) defaultId = items.isEmpty ? null : items.first.id;
    _commit();
  }

  void select(String id) {
    defaultId = id;
    _commit();
  }
}
