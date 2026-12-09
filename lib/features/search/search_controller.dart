import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';

class RecentSearchController extends ChangeNotifier {
  RecentSearchController(this._s);
  final StorageService _s;
  List<String> recents = [];

  void load() {
    recents = _s.readStrings('recent_searches');
    notifyListeners();
  }

  void add(String q) {
    final t = q.trim();
    if (t.length < 2) return;
    recents.remove(t);
    recents.insert(0, t);
    if (recents.length > 8) recents = recents.sublist(0, 8);
    _s.writeStrings('recent_searches', recents);
    notifyListeners();
  }

  void remove(String q) {
    recents.remove(q);
    _s.writeStrings('recent_searches', recents);
    notifyListeners();
  }

  void clear() {
    recents = [];
    _s.writeStrings('recent_searches', recents);
    notifyListeners();
  }
}
