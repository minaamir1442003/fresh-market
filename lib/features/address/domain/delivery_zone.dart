/// Delivery pricing per area. Edit the numbers here only.
class DeliveryZone {
  const DeliveryZone(this.id, this.ar, this.en, this.fee, this.freeFrom);
  final String id;
  final String ar, en;

  /// Delivery fee in EGP for this area.
  final double fee;

  /// Orders at or above this subtotal get free delivery in this area.
  final double freeFrom;

  String name(bool isAr) => isAr ? ar : en;
}

/// A selectable area (Roxy, Zayed, Tagamoa ...). Each area has its OWN delivery
/// fee (it depends on how far it is from the store). The free-delivery
/// threshold still comes from the governorate [zone].
class DeliveryArea {
  const DeliveryArea(
      this.id, this.zone, this.ar, this.en, this.lat, this.lng, this.fee);
  final String id;

  /// Governorate id (see [DeliveryZones]).
  final String zone;
  final String ar, en;
  final double lat, lng;

  /// Delivery fee in EGP for this area.
  final double fee;

  String name(bool isAr) => isAr ? ar : en;

  /// "Roxy, Cairo" / "روكسي، القاهرة"
  String fullName(bool isAr) {
    final z = DeliveryZones.of(zone);
    return isAr ? '$ar، ${z.ar}' : '$en, ${z.en}';
  }

  /// What the cart needs: this area's fee + its governorate's free-delivery limit.
  DeliveryZone get deliveryZone =>
      DeliveryZone(id, ar, en, fee, DeliveryZones.of(zone).freeFrom);
}

class DeliveryZones {
  DeliveryZones._();

  static const cairo = DeliveryZone('cairo', 'القاهرة', 'Cairo', 70, 500);
  static const giza = DeliveryZone('giza', 'الجيزة', 'Giza', 80, 600);
  static const qalyubia =
      DeliveryZone('qalyubia', 'القليوبية', 'Qalyubia', 90, 700);
  static const ismailia =
      DeliveryZone('ismailia', 'الإسماعيلية', 'Ismailia', 140, 1500);
  static const suez = DeliveryZone('suez', 'السويس', 'Suez', 150, 1500);
  static const dakahlia =
      DeliveryZone('dakahlia', 'الدقهلية', 'Dakahlia', 150, 1500);
  static const gharbia =
      DeliveryZone('gharbia', 'الغربية', 'Gharbia', 150, 1500);
  static const portSaid =
      DeliveryZone('portsaid', 'بورسعيد', 'Port Said', 170, 2000);
  static const alexandria =
      DeliveryZone('alexandria', 'الإسكندرية', 'Alexandria', 180, 2000);

  static const all = <String, DeliveryZone>{
    'cairo': cairo,
    'giza': giza,
    'qalyubia': qalyubia,
    'ismailia': ismailia,
    'suez': suez,
    'dakahlia': dakahlia,
    'gharbia': gharbia,
    'portsaid': portSaid,
    'alexandria': alexandria,
  };

  /// Used before the user picks an address.
  static const defaultZone = cairo;

  static DeliveryZone of(String id) => all[id] ?? defaultZone;
}
