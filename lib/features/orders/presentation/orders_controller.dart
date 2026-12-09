import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/services/local_notification_service.dart';
import '../../address/domain/address.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../catalog/domain/catalog.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../domain/order.dart';

/// Orders + a tiny "backend simulator": a 1-second ticker moves every active
/// order through its stages and fires a real notification at each step.
/// Replace [_tick] with push / websocket events when the API exists.
class OrdersController extends ChangeNotifier {
  OrdersController(this._repo, this._notifs);
  final OrdersRepository _repo;
  final NotificationsController _notifs;

  List<AppOrder> orders = [];
  Timer? _timer;
  DateTime now = DateTime.now();

  List<AppOrder> get ongoing => orders.where((o) => o.isOngoing(now)).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<AppOrder> get history => orders.where((o) => !o.isOngoing(now)).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  AppOrder? byId(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  void load() {
    orders = _repo.load();
    now = DateTime.now();
    _syncTimer();
    notifyListeners();
  }

  void clearMemory() {
    orders = [];
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void _commit() {
    now = DateTime.now();
    _repo.save(orders);
    _syncTimer();
    notifyListeners();
  }

  void _syncTimer() {
    final need = orders.any((o) => o.isOngoing(DateTime.now()));
    if (need && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } else if (!need && _timer != null) {
      _timer!.cancel();
      _timer = null;
    }
  }

  void _tick() {
    now = DateTime.now();
    var changed = false;
    for (final o in orders) {
      final phase = o.phase(now);
      if (phase == OrderPhase.cancelled || phase == OrderPhase.scheduled)
        continue;
      final s = o.stage(now);
      if (s > o.notifiedStage) {
        o.notifiedStage = s;
        changed = true;
        _notifyStage(o, s);
      }
    }
    if (changed) _repo.save(orders);
    _syncTimer();
    notifyListeners();
  }

  void _notifyStage(AppOrder o, int stage) {
    if (stage < 1) return;
    final k = 'n_stage_$stage';
    _notifs.push(
      type: 'order',
      titleAr: AppStrings.get('${k}_t', 'ar'),
      titleEn: AppStrings.get('${k}_t', 'en'),
      bodyAr: AppStrings.get('${k}_b', 'ar', {'id': o.id}),
      bodyEn: AppStrings.get('${k}_b', 'en', {'id': o.id}),
      orderId: o.id,
      // The OS already has this stage scheduled (see _scheduleStages), so skip a 2nd system one.
      system: false,
    );
  }

  /// Schedules every future stage with the OS alarm manager, so the
  /// notifications arrive even if the app is closed or killed.
  void _scheduleStages(AppOrder o) {
    for (var s = 1; s < AppConfig.stageStarts.length; s++) {
      final k = 'n_stage_$s';
      _notifs.scheduleSystem(
        id: LocalNotificationService.orderStageId(o.id, s),
        at: o.stageTime(s),
        titleAr: AppStrings.get('${k}_t', 'ar'),
        titleEn: AppStrings.get('${k}_t', 'en'),
        bodyAr: AppStrings.get('${k}_b', 'ar', {'id': o.id}),
        bodyEn: AppStrings.get('${k}_b', 'en', {'id': o.id}),
        payload: 'order:${o.id}', // tap => live tracking
      );
    }
  }

  /// Builds an order from the current cart and stores it.
  AppOrder place({
    required CartController cart,
    required CatalogRepository catalog,
    required Address address,
    required String paymentId,
    String paymentNote = '',
    DateTime? scheduledAt,
    String slotAr = '',
    String slotEn = '',
    String note = '',
  }) {
    final items = <OrderItem>[];
    for (final l in cart.lines) {
      final p = catalog.byId(l.productId);
      if (p == null) continue;
      items.add(OrderItem(
        productId: p.id,
        nameAr: p.ar,
        nameEn: p.en,
        unitAr: p.unitAr,
        unitEn: p.unitEn,
        qty: l.qty,
        lineTotal: cart.lineTotal(l),
        option: l.option,
      ));
    }
    // Offer packages: every product inside is listed (qty x number of packages)
    // at its normal price; the package discount is part of `cart.discount`.
    for (final e in cart.bundleLines) {
      for (final i in e.bundle.items) {
        final p = catalog.byId(i.productId);
        if (p == null) continue;
        items.add(OrderItem(
          productId: p.id,
          nameAr: p.ar,
          nameEn: p.en,
          unitAr: p.unitAr,
          unitEn: p.unitEn,
          qty: i.qty * e.qty,
          lineTotal: double.parse((p.price * i.qty * e.qty).toStringAsFixed(2)),
        ));
      }
    }
    final seq = _repo.nextSeq();
    final order = AppOrder(
      id: 'FR-$seq',
      createdAt: DateTime.now(),
      items: items,
      subtotal: cart.subtotal,
      discount: cart.discount,
      deliveryFee: cart.deliveryFee,
      total: cart.total,
      paymentId: paymentId,
      paymentNote: paymentNote,
      addressAr: address.line(true),
      addressEn: address.line(false),
      lat: address.lat,
      lng: address.lng,
      scheduledAt: scheduledAt,
      slotAr: slotAr,
      slotEn: slotEn,
      note: note,
      couponCode: cart.couponActive ? cart.couponCode : null,
      courierIdx: seq % Courier.all.length,
    );
    orders.insert(0, order);
    _commit();
    _scheduleStages(order);
    _notifs.push(
      type: 'order',
      titleAr: AppStrings.get('n_stage_0_t', 'ar'),
      titleEn: AppStrings.get('n_stage_0_t', 'en'),
      bodyAr: AppStrings.get('n_stage_0_b', 'ar', {'id': order.id}),
      bodyEn: AppStrings.get('n_stage_0_b', 'en', {'id': order.id}),
      orderId: order.id,
    );
    return order;
  }

  void cancel(String id) {
    final o = byId(id);
    if (o == null) return;
    o.cancelled = true;
    _commit();
    _notifs.cancelSystem([
      for (var s = 1; s < AppConfig.stageStarts.length; s++)
        LocalNotificationService.orderStageId(o.id, s)
    ]);
    _notifs.push(
      type: 'order',
      titleAr: AppStrings.get('n_cancel_t', 'ar'),
      titleEn: AppStrings.get('n_cancel_t', 'en'),
      bodyAr: AppStrings.get('n_cancel_b', 'ar', {'id': o.id}),
      bodyEn: AppStrings.get('n_cancel_b', 'en', {'id': o.id}),
      orderId: o.id,
    );
  }

  void rate(String id, int stars, String comment) {
    final o = byId(id);
    if (o == null) return;
    o.rating = stars;
    o.ratingComment = comment;
    _commit();
  }

  /// Adds two delivered orders so a brand-new account looks lived-in.
  void seedHistory(CatalogRepository catalog, Address address) {
    OrderItem it(String id, int q, {double? opt}) {
      final p = catalog.byId(id)!;
      return OrderItem(
        productId: id,
        nameAr: p.ar,
        nameEn: p.en,
        unitAr: p.unitAr,
        unitEn: p.unitEn,
        qty: q,
        lineTotal: p.price * q * (opt ?? 1),
        option: opt,
      );
    }

    AppOrder make(String id, int daysAgo, List<OrderItem> items, String pay,
        String note) {
      final sub = items.fold(0.0, (a, e) => a + e.lineTotal);
      final fee = sub >= 500 ? 0.0 : 15.0;
      return AppOrder(
        id: id,
        createdAt: DateTime.now().subtract(Duration(days: daysAgo, hours: 2)),
        items: items,
        subtotal: sub,
        discount: 0,
        deliveryFee: fee,
        total: sub + fee,
        paymentId: pay,
        paymentNote: note,
        addressAr: address.line(true),
        addressEn: address.line(false),
        lat: address.lat,
        lng: address.lng,
        forcedDelivered: true,
        notifiedStage: 5,
        courierIdx: daysAgo % Courier.all.length,
      );
    }

    orders.addAll([
      make(
          'FR-7610',
          9,
          [it('oil_sunflower', 1), it('rice_egyptian', 2), it('penne', 3)],
          'cash',
          ''),
      make(
          'FR-6950',
          20,
          [
            it('banana', 1, opt: 1.5),
            it('baladi_bread', 2),
            it('potato', 2, opt: 2),
            it('eggs_white_30', 1),
            it('milk_juhayna', 2)
          ],
          'card',
          '4129'),
    ]);
    _commit();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
