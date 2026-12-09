import 'package:flutter/material.dart';

import '../../../core/router/routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/app_toast.dart';
import '../../settings/presentation/settings_controller.dart';

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.createdAt,
    this.read = false,
    this.orderId,
  });

  final String id;
  final String type; // order | offer | system
  final String titleAr, titleEn, bodyAr, bodyEn;
  final DateTime createdAt;
  bool read;
  final String? orderId;

  String title(bool ar) => ar ? titleAr : titleEn;
  String body(bool ar) => ar ? bodyAr : bodyEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'ta': titleAr,
        'te': titleEn,
        'ba': bodyAr,
        'be': bodyEn,
        'at': createdAt.toIso8601String(),
        'read': read,
        'order': orderId,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        type: j['type'] as String,
        titleAr: j['ta'] as String,
        titleEn: j['te'] as String,
        bodyAr: j['ba'] as String,
        bodyEn: j['be'] as String,
        createdAt: DateTime.parse(j['at'] as String),
        read: j['read'] as bool? ?? false,
        orderId: j['order'] as String?,
      );
}

/// Inbox + the single entry point for "something happened":
/// shows the glass banner, a real system notification and stores it.
class NotificationsController extends ChangeNotifier {
  NotificationsController(this._s, this._local, this._settings);
  final StorageService _s;
  final LocalNotificationService _local;
  final SettingsController _settings;

  List<AppNotification> items = [];
  int get unread => items.where((e) => !e.read).length;

  void load() {
    items = _s.readList('notifications').map(AppNotification.fromJson).toList();
    notifyListeners();
  }

  void _save() =>
      _s.writeJson('notifications', items.map((e) => e.toJson()).toList());

  Future<void> push({
    required String type,
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    String? orderId,
    bool store = true,
    bool showBanner = true,
    // false when the OS already has this notification scheduled (avoids a duplicate).
    bool system = true,
  }) async {
    final n = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      titleAr: titleAr,
      titleEn: titleEn,
      bodyAr: bodyAr,
      bodyEn: bodyEn,
      createdAt: DateTime.now(),
      orderId: orderId,
    );
    if (store) {
      items.insert(0, n);
      if (items.length > 60) items = items.sublist(0, 60);
      _save();
      notifyListeners();
    }
    final allowed = switch (type) {
      'order' => _settings.notifOrders,
      'offer' => _settings.notifOffers,
      _ => true,
    };
    if (!allowed || !showBanner) return;
    final ar = _settings.isAr;
    AppToast.show(
      title: n.title(ar),
      message: n.body(ar),
      type: type == 'order'
          ? ToastType.order
          : type == 'offer'
              ? ToastType.offer
              : ToastType.info,
      onTap: orderId == null
          ? () => AppToast.navigatorKey.currentState
              ?.pushNamed(Routes.notifications)
          : () => AppToast.navigatorKey.currentState
              ?.pushNamed(Routes.tracking, arguments: orderId),
    );
    if (system) await _local.show(title: n.title(ar), body: n.body(ar));
  }

  /// Hands a future notification to the OS so it arrives even when the app is closed.
  Future<void> scheduleSystem({
    required int id,
    required DateTime at,
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    String? payload,
  }) async {
    if (!_settings.notifOrders) return;
    final ar = _settings.isAr;
    await _local.scheduleAt(
        id: id,
        at: at,
        title: ar ? titleAr : titleEn,
        body: ar ? bodyAr : bodyEn,
        payload: payload);
  }

  Future<void> cancelSystem(Iterable<int> ids) => _local.cancelIds(ids);

  void markAllRead() {
    for (final n in items) {
      n.read = true;
    }
    _save();
    notifyListeners();
  }

  void markRead(String id) {
    for (final n in items) {
      if (n.id == id) n.read = true;
    }
    _save();
    notifyListeners();
  }

  void remove(String id) {
    items.removeWhere((e) => e.id == id);
    _save();
    notifyListeners();
  }

  void clear() {
    items = [];
    _save();
    notifyListeners();
  }
}
