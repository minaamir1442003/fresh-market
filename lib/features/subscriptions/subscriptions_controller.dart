import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';

class Subscription {
  Subscription({
    required this.id,
    required this.listId,
    required this.frequency,
    required this.startedAt,
    this.active = true,
  });
  final String id;
  final String listId;
  final String frequency; // weekly | monthly
  final DateTime startedAt;
  bool active;

  DateTime get nextDelivery {
    final step = frequency == 'weekly' ? 7 : 30;
    var d = startedAt.add(Duration(days: step));
    final now = DateTime.now();
    while (d.isBefore(now)) {
      d = d.add(Duration(days: step));
    }
    return d;
  }

  Map<String, dynamic> toJson() =>
      {'id': id, 'list': listId, 'f': frequency, 'at': startedAt.toIso8601String(), 'a': active};
  factory Subscription.fromJson(Map<String, dynamic> j) => Subscription(
        id: j['id'] as String,
        listId: j['list'] as String,
        frequency: j['f'] as String,
        startedAt: DateTime.parse(j['at'] as String),
        active: j['a'] as bool? ?? true,
      );
}

/// Recurring deliveries built from a shopping list.
/// (Without a backend they are stored and shown; a server job would place the orders.)
class SubscriptionsController extends ChangeNotifier {
  SubscriptionsController(this._s);
  final StorageService _s;
  List<Subscription> items = [];

  int get activeCount => items.where((e) => e.active).length;

  void load() {
    items = _s.readList('subscriptions').map(Subscription.fromJson).toList();
    notifyListeners();
  }

  void _commit() {
    _s.writeJson('subscriptions', items.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  void add(String listId, String frequency) {
    items.removeWhere((e) => e.listId == listId);
    items.add(Subscription(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      listId: listId,
      frequency: frequency,
      startedAt: DateTime.now(),
    ));
    _commit();
  }

  void toggle(String id) {
    for (final s in items) {
      if (s.id == id) s.active = !s.active;
    }
    _commit();
  }

  void remove(String id) {
    items.removeWhere((e) => e.id == id);
    _commit();
  }
}
