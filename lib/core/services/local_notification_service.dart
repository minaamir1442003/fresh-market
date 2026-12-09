import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/notifications/domain/offer_pool.dart';
import '../../features/notifications/notification_router.dart';
import '../config/app_config.dart';

/// Real system notifications (status bar / lock screen).
/// - [show]: instant notification (order stages, OTP).
/// - [scheduleOffers]: daily offer notifications scheduled with the OS,
///   so they fire even if the app is in the background or fully closed.
/// Works on Android & iOS. Silently disabled on web/desktop.
class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  int _id = 100;

  /// Scheduled offer ids live in their own range so they never clash with [show].
  static const int _offerIdBase = 100000;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (!_supported) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
        // tap while the app is open or in the background
        onDidReceiveNotificationResponse: (r) =>
            NotificationRouter.handle(r.payload),
      );
      await _initTimeZone();
      _ready = true;
      // tap that launched the app from a fully closed state
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        NotificationRouter.handle(launch!.notificationResponse?.payload);
      }
    } catch (e) {
      debugPrint('Notification init failed: $e');
    }
  }

  Future<void> _initTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }
  }

  /// Ask the OS for permission (Android 13+ / iOS). Safe to call many times.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final a = await android?.requestNotificationsPermission();
      final i =
          await ios?.requestPermissions(alert: true, badge: true, sound: true);
      return a ?? i ?? true;
    } catch (_) {
      return false;
    }
  }

  NotificationDetails _details(
          {required String channelId, required String channelName}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelName,
          importance: Importance.max,
          priority: Priority.high,
          color: const Color(0xFFE6007E),
        ),
        iOS: const DarwinNotificationDetails(
            presentAlert: true, presentSound: true),
      );

  Future<void> show(
      {required String title, required String body, String? payload}) async {
    if (!_ready) return;
    try {
      _id = (_id + 1) % 100000;
      await _plugin.show(
        _id,
        title,
        body,
        _details(
            channelId: 'fresh_market_main', channelName: 'Orders & offers'),
        payload: payload,
      );
    } catch (e) {
      debugPrint('Notification show failed: $e');
    }
  }

  /// Stable notification id for one stage of one order (so it can be cancelled later).
  static int orderStageId(String orderId, int stage) {
    final n = int.tryParse(orderId.replaceAll(RegExp(r'\D'), '')) ?? 0;
    return 200000 + (n % 10000) * 10 + stage;
  }

  /// Schedules a one-off notification at [at]. It is handed to the OS alarm manager,
  /// so it is delivered even if the app is closed / removed from memory.
  /// Uses an exact alarm (needed for second-level timing) and falls back to inexact.
  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  }) async {
    if (!_ready) return;
    final when = tz.TZDateTime.from(at, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    final details = _details(
        channelId: 'fresh_market_main', channelName: 'Orders & offers');
    Future<void> go(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          details,
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: payload,
        );
    try {
      await go(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      try {
        await go(AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (e) {
        debugPrint('Schedule failed: $e');
      }
    }
  }

  Future<void> cancelIds(Iterable<int> ids) async {
    if (!_ready) return;
    for (final id in ids) {
      try {
        await _plugin.cancel(id);
      } catch (_) {}
    }
  }

  /// (Re)schedules the next [AppConfig.offerDaysAhead] days of offer notifications,
  /// [AppConfig.offerNotifyTimes] each day, each one with a different message
  /// from the 100-message [OfferPool]. Call on every app start and when the
  /// language changes (it cancels the previous schedule first).
  Future<void> scheduleOffers({required bool isAr}) async {
    if (!_ready) return;
    try {
      final total =
          AppConfig.offerDaysAhead * AppConfig.offerNotifyTimes.length;
      for (var i = 0; i < total; i++) {
        await _plugin.cancel(_offerIdBase + i);
      }

      final now = tz.TZDateTime.now(tz.local);
      final details = _details(
          channelId: 'fresh_market_offers',
          channelName: isAr ? 'العروض' : 'Offers');
      var n = 0;
      for (var d = 0; d < AppConfig.offerDaysAhead; d++) {
        for (var s = 0; s < AppConfig.offerNotifyTimes.length; s++) {
          final (h, m) = AppConfig.offerNotifyTimes[s];
          final at =
              tz.TZDateTime(tz.local, now.year, now.month, now.day + d, h, m);
          if (!at.isAfter(now)) continue;
          final day = at.difference(tz.TZDateTime.utc(1970)).inDays;
          final msg = OfferPool.pick(day, s);
          await _plugin.zonedSchedule(
            _offerIdBase + n++,
            msg.title(isAr),
            msg.body(isAr),
            at,
            details,
            // Inexact = no special "exact alarm" permission; may drift a few minutes.
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: msg.payload, // tap => opens this product
          );
        }
      }
    } catch (e) {
      debugPrint('Offer scheduling failed: $e');
    }
  }
}
