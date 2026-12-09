class Place {
  const Place(this.areaAr, this.areaEn, this.streetAr, this.streetEn, this.lat,
      this.lng,
      [this.zone = 'cairo']);
  final String areaAr, areaEn, streetAr, streetEn;
  final double lat, lng;

  /// Delivery zone id (see DeliveryZones).
  final String zone;
  String area(bool ar) => ar ? areaAr : areaEn;
  String street(bool ar) => ar ? streetAr : streetEn;
}

class Address {
  Address({
    required this.id,
    required this.type,
    required this.areaAr,
    required this.areaEn,
    required this.streetAr,
    required this.streetEn,
    required this.lat,
    required this.lng,
    this.building = '',
    this.floor = '',
    this.landmark = '',
    this.areaId = '',
  });

  final String id;

  /// Delivery area id (see PlacesData.areas). Empty on addresses saved by older versions.
  final String areaId;
  final String type; // home | work | other
  final String areaAr, areaEn, streetAr, streetEn;
  final double lat, lng;
  final String building, floor, landmark;

  String area(bool ar) => ar ? areaAr : areaEn;
  String street(bool ar) => ar ? streetAr : streetEn;

  String line(bool ar) {
    final parts = <String>[
      if (building.isNotEmpty) building,
      street(ar),
      area(ar),
    ];
    return parts.join(ar ? '، ' : ', ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'aa': areaAr,
        'ae': areaEn,
        'sa': streetAr,
        'se': streetEn,
        'lat': lat,
        'lng': lng,
        'b': building,
        'f': floor,
        'l': landmark,
        'ai': areaId,
      };

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        id: j['id'] as String,
        type: j['type'] as String,
        areaAr: j['aa'] as String,
        areaEn: j['ae'] as String,
        streetAr: j['sa'] as String,
        streetEn: j['se'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        building: j['b'] as String? ?? '',
        floor: j['f'] as String? ?? '',
        landmark: j['l'] as String? ?? '',
        areaId: j['ai'] as String? ?? '',
      );
}

abstract class AddressRepository {
  List<Address> load();
  String? loadDefaultId();
  Future<void> save(List<Address> list, String? defaultId);
}
