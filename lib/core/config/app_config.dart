/// Central place for business constants. When a real backend arrives,
/// these become remote-config values.
class AppConfig {
  AppConfig._();

  static const double freeDeliveryThreshold = 500;
  static const double minOrder = 150;
  // Delivery fee + free-delivery threshold are per area: see features/address/domain/delivery_zone.dart

  static const int otpLength = 4;
  static const int otpResendSeconds = 45;

  /// Seeds 2 delivered orders + 2 shopping lists for a new account so the
  /// app looks "alive" in the launch video. Set to false for production.
  static const bool seedDemoData = true;

  /// Order simulation (no backend): second at which each stage starts.
  /// 0 received, 1 preparing, 2 packed, 3 courier picked, 4 on the way, 5 delivered.
  static const List<int> stageStarts = [0, 15, 30, 45, 60, 120];

  static const double storeLat = 30.0715;
  static const double storeLng = 31.3290;

  /// Daily offer push notifications (work even when the app is closed).
  /// Each entry is (hour, minute) in 24h local time, 12 PM and 9 PM.
  static const List<(int, int)> offerNotifyTimes = [(12, 0), (21, 0)];
  static const int offerSlotsPerDay =
      2; // keep equal to offerNotifyTimes.length
  /// How many days ahead are scheduled. Re-scheduled on every app launch.
  static const int offerDaysAhead = 14;

  // ── Promo popup (image + "Browse the offer" button) ─────────────────────────
  static const bool promoEnabled = true;

  /// The popup appears on every N-th app launch (2 => 2nd, 4th, 6th ...).
  static const int promoEveryNLaunches = 2;

  /// Delay after the home screen appears, so the popup does not fight the page animations.
  static const int promoDelayMs = 900;

  // ── Rewards: scratch card gift after delivery ───────────────────────────────
  static const bool rewardsEnabled = true;

  /// (points, weight). Higher weight => more common. Total weight = 100 here.
  static const List<(int, int)> scratchPrizes = [
    (10, 40),
    (20, 30),
    (30, 15),
    (50, 10),
    (100, 5),
  ];

  static const String supportPhone = '19000';
  static const String version = '1.0.0';
}
