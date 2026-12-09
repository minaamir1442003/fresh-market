/// What happens when the user taps the button on a promo ad.
enum PromoAction { offers, categories, search, category, product }

/// One promo image shown in the launch popup.
///
/// Images live in  assets/images/promos/  and are named  promo_01.png ... promo_20.png
/// (.jpg also works). To make a specific ad open something else than the Offers tab,
/// add it to [PromoAds.custom] below.
class PromoAd {
  const PromoAd(this.id, {this.action = PromoAction.offers, this.arg});

  final int id;
  final PromoAction action;

  /// search  -> the search text
  /// category -> category id
  /// product  -> product id
  final String? arg;

  String get _name => 'promo_${id.toString().padLeft(2, '0')}';
  String get image => 'assets/images/promos/$_name.png';
  String get imageJpg => 'assets/images/promos/$_name.jpg';
}

class PromoAds {
  PromoAds._();

  /// How many images you plan to add (promo_01 ... promo_20).
  static const int count = 20;

  /// Optional per-ad overrides, e.g.
  ///   3: PromoAd(3, action: PromoAction.search, arg: 'عصير'),
  ///   5: PromoAd(5, action: PromoAction.category, arg: 'fruits'),
  ///   7: PromoAd(7, action: PromoAction.product, arg: 'banana'),
  static const Map<int, PromoAd> custom = {};

  static final List<PromoAd> all = [
    for (var i = 1; i <= count; i++) custom[i] ?? PromoAd(i),
  ];
}
