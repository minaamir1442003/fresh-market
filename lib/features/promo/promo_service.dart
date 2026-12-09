import '../../core/config/app_config.dart';
import '../../core/services/storage_service.dart';
import 'promo_ad.dart';

/// Decides when the promo popup is shown and which image comes next.
///
/// * counts app launches (stored on the device, not per user)
/// * shows the popup on every [AppConfig.promoEveryNLaunches]-th launch
/// * at most once per launch
/// * walks through the images one by one (1, 2, 3 ... 20, then again)
class PromoService {
  PromoService(this._storage);
  final StorageService _storage;

  static const _kLaunches = 'promo_launches';
  static const _kCursor = 'promo_cursor';

  int _launches = 0;
  bool _counted = false;
  bool _shownThisLaunch = false;

  int get launches => _launches;

  /// Call once, from main().
  void registerLaunch() {
    if (_counted) return;
    _counted = true;
    final saved =
        int.tryParse(_storage.getString(_kLaunches, global: true) ?? '') ?? 0;
    _launches = saved + 1;
    _storage.setString(_kLaunches, '$_launches', global: true);
  }

  bool get shouldShow =>
      AppConfig.promoEnabled &&
      PromoAds.all.isNotEmpty &&
      !_shownThisLaunch &&
      _launches > 0 &&
      _launches % AppConfig.promoEveryNLaunches == 0;

  /// Returns the next ad and marks this launch as "already shown".
  PromoAd takeNext() {
    _shownThisLaunch = true;
    final cursor =
        int.tryParse(_storage.getString(_kCursor, global: true) ?? '') ?? 0;
    final ads = PromoAds.all;
    final ad = ads[cursor % ads.length];
    _storage.setString(_kCursor, '${(cursor + 1) % ads.length}', global: true);
    return ad;
  }
}
