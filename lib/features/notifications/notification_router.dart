import 'package:flutter/material.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/app_toast.dart';
import '../catalog/presentation/product_widgets.dart';

/// Opens the right screen when the user taps a notification.
/// Works for all three cases: app in foreground, in background, or fully closed.
///
/// Payloads:  product:<productId>   -> product page
///            order:<orderId>       -> live tracking
///
/// A tap that arrives before the home screen exists (cold start, login, splash)
/// is kept in [_pending] and opened as soon as the home screen is ready.
class NotificationRouter {
  NotificationRouter._();

  static String? _pending;
  static bool _shellReady = false;

  /// Called by the notification plugin (and on cold start).
  static void handle(String? payload) {
    if (payload == null || payload.isEmpty) return;
    _pending = payload;
    if (_shellReady) consume();
  }

  /// Home screen mounted / unmounted.
  static void setShellReady(bool ready) {
    _shellReady = ready;
    if (ready) consume();
  }

  static void consume() {
    final p = _pending;
    final nav = AppToast.navigatorKey.currentState;
    if (p == null || nav == null) return;
    _pending = null;
    final i = p.indexOf(':');
    if (i < 0) return;
    final kind = p.substring(0, i);
    final id = p.substring(i + 1);
    switch (kind) {
      case 'product':
        nav.pushNamed(Routes.product, arguments: ProductArgs(id, 'notif_$id'));
      case 'order':
        nav.pushNamed(Routes.tracking, arguments: id);
    }
  }
}
