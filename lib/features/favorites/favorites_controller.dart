import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController(this._s);
  final StorageService _s;

  List<String> ids = [];

  void load() {
    ids = _s.readStrings('favorites');
    notifyListeners();
  }

  bool isFav(String id) => ids.contains(id);

  /// Returns the new state (true = now favourite).
  bool toggle(String id) {
    final now = !ids.contains(id);
    if (now) {
      ids.insert(0, id);
    } else {
      ids.remove(id);
    }
    _s.writeStrings('favorites', ids);
    notifyListeners();
    return now;
  }

  void remove(String id) {
    ids.remove(id);
    _s.writeStrings('favorites', ids);
    notifyListeners();
  }
}
