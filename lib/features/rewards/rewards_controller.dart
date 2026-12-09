import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/services/storage_service.dart';
import '../orders/domain/order.dart';

/// One claimed scratch card.
class RewardEntry {
  const RewardEntry({required this.orderId, required this.points, required this.at});
  final String orderId;
  final int points;
  final DateTime at;

  Map<String, dynamic> toJson() => {'o': orderId, 'p': points, 'at': at.toIso8601String()};

  factory RewardEntry.fromJson(Map<String, dynamic> j) => RewardEntry(
        orderId: j['o'] as String,
        points: j['p'] as int,
        at: DateTime.parse(j['at'] as String),
      );
}

/// Loyalty points won with the "scratch card" gift that appears after an order is delivered.
///
/// * one gift per delivered order
/// * the prize of an order is fixed (derived from the order id), so closing the screen
///   and coming back never gives a new roll
/// * balance = sum of the claimed cards (stored per user)
class RewardsController extends ChangeNotifier {
  RewardsController(this._storage);
  final StorageService _storage;

  static const _key = 'rewards';
  List<RewardEntry> _history = [];

  List<RewardEntry> get history => List.unmodifiable(_history);
  int get points => _history.fold(0, (a, e) => a + e.points);

  void load() {
    final m = _storage.readMap(_key);
    try {
      _history = m == null
          ? []
          : (m['h'] as List)
              .map((e) => RewardEntry.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
    } catch (_) {
      _history = [];
    }
    notifyListeners();
  }

  void _save() => _storage.writeJson(_key, {'h': _history.map((e) => e.toJson()).toList()});

  RewardEntry? entryFor(String orderId) {
    for (final e in _history) {
      if (e.orderId == orderId) return e;
    }
    return null;
  }

  bool isClaimed(String orderId) => entryFor(orderId) != null;

  /// Delivered (for real, not the demo history), not cancelled and not claimed yet.
  bool canClaim(AppOrder o, DateTime now) =>
      AppConfig.rewardsEnabled &&
      !o.forcedDelivered &&
      o.phase(now) == OrderPhase.delivered &&
      !isClaimed(o.id);

  /// Weighted prize taken from [AppConfig.scratchPrizes]; same order id => same prize.
  int prizeFor(String orderId) {
    final prizes = AppConfig.scratchPrizes;
    final total = prizes.fold<int>(0, (a, p) => a + p.$2);
    var h = 17;
    for (final c in orderId.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    var roll = math.Random(h).nextInt(total);
    for (final p in prizes) {
      if (roll < p.$2) return p.$1;
      roll -= p.$2;
    }
    return prizes.first.$1;
  }

  /// Stores the prize of [orderId] (only once) and returns it.
  int claim(String orderId) {
    final existing = entryFor(orderId);
    if (existing != null) return existing.points;
    final p = prizeFor(orderId);
    _history.insert(0, RewardEntry(orderId: orderId, points: p, at: DateTime.now()));
    _save();
    notifyListeners();
    return p;
  }
}
