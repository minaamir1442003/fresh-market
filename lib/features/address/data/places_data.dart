import 'dart:math' as math;

import '../domain/address.dart';
import '../domain/delivery_zone.dart';

/// Small offline "geocoder" for the demo. Real app: Google / Mapbox geocoding.
class PlacesData {
  PlacesData._();

  static const places = <Place>[
    Place('مدينة نصر، القاهرة', 'Nasr City, Cairo', 'شارع عباس العقاد',
        'Abbas El Akkad St', 30.0561, 31.3437),
    Place('مدينة نصر، القاهرة', 'Nasr City, Cairo', 'شارع مكرم عبيد',
        'Makram Ebeid St', 30.0626, 31.3470),
    Place('مدينة نصر، القاهرة', 'Nasr City, Cairo', 'شارع الطيران',
        'El Tayaran St', 30.0690, 31.3380),
    Place('مصر الجديدة، القاهرة', 'Heliopolis, Cairo', 'شارع المرغني',
        'El Merghany St', 30.0910, 31.3225),
    Place('المعادي، القاهرة', 'Maadi, Cairo', 'شارع ٩', 'Road 9', 29.9602,
        31.2569),
    Place('التجمع الخامس، القاهرة', 'Fifth Settlement, Cairo',
        'شارع التسعين الجنوبي', 'South 90th St', 30.0074, 31.4913),
    Place('الزمالك، القاهرة', 'Zamalek, Cairo', 'شارع ٢٦ يوليو',
        '26th of July St', 30.0626, 31.2197),
    Place('الدقي، الجيزة', 'Dokki, Giza', 'شارع التحرير', 'Tahrir St', 30.0383,
        31.2108, 'giza'),
    Place('المهندسين، الجيزة', 'Mohandessin, Giza', 'شارع جامعة الدول العربية',
        'Arab League St', 30.0561, 31.2003, 'giza'),
    Place('فيصل، الجيزة', 'Faisal, Giza', 'شارع فيصل', 'Faisal St', 30.0131,
        31.1665, 'giza'),
    Place('الشروق، القاهرة', 'El Shorouk, Cairo', 'الحي الأول',
        'First District', 30.1215, 31.6026),
    Place('الرحاب، القاهرة', 'Al Rehab, Cairo', 'شارع الخدمات', 'Services St',
        30.0635, 31.4920),
    Place('6 أكتوبر، الجيزة', '6th of October, Giza', 'المحور المركزي',
        'Central Axis', 29.9285, 30.9188, 'giza'),
    Place('الشيخ زايد، الجيزة', 'Sheikh Zayed, Giza', 'شارع التسعين',
        'El Tesaeen St', 30.0131, 30.9890, 'giza'),
    Place('شبرا الخيمة، القليوبية', 'Shubra El Kheima, Qalyubia', 'شارع الترعة',
        'El Tour3a St', 30.1286, 31.2422, 'qalyubia'),
    Place('بنها، القليوبية', 'Banha, Qalyubia', 'شارع سعد زغلول',
        'Saad Zaghloul St', 30.4660, 31.1848, 'qalyubia'),
    Place('وسط الإسماعيلية', 'Downtown Ismailia', 'شارع سعد زغلول',
        'Saad Zaghloul St', 30.5965, 32.2715, 'ismailia'),
    Place('حي الشيخ زايد، الإسماعيلية', 'Sheikh Zayed District, Ismailia',
        'شارع الثلاثيني', 'El Talatini St', 30.5890, 32.2780, 'ismailia'),
    Place('القنطرة، الإسماعيلية', 'Qantara, Ismailia', 'شارع الجلاء',
        'El Galaa St', 30.8561, 32.3066, 'ismailia'),
    Place('السويس', 'Suez', 'شارع الجيش', 'El Geish St', 29.9668, 32.5498,
        'suez'),
    Place('المنصورة، الدقهلية', 'Mansoura, Dakahlia', 'شارع الجمهورية',
        'El Gomhoria St', 31.0409, 31.3785, 'dakahlia'),
    Place('طنطا، الغربية', 'Tanta, Gharbia', 'شارع البحر', 'El Bahr St',
        30.7865, 31.0004, 'gharbia'),
    Place('بورسعيد', 'Port Said', 'شارع فلسطين', 'Palestine St', 31.2653,
        32.3019, 'portsaid'),
    Place('سموحة، الإسكندرية', 'Smouha, Alexandria', 'شارع فوزي معاذ',
        'Fawzy Moaz St', 31.2156, 29.9427, 'alexandria'),
    Place('سيدي جابر، الإسكندرية', 'Sidi Gaber, Alexandria', 'شارع الإسكندرية',
        'Alexandria St', 31.2205, 29.9420, 'alexandria'),
    Place('ستانلي، الإسكندرية', 'Stanley, Alexandria', 'كورنيش الإسكندرية',
        'Alexandria Corniche', 31.2330, 29.9460, 'alexandria'),
  ];

  /// Areas the customer picks from (grouped by governorate in the picker).
  /// Each one has its own delivery fee (EGP): the farther from the store, the
  /// higher the fee. Edit the numbers here only.
  static const areas = <DeliveryArea>[
    // ── Cairo
    DeliveryArea(
        'nasr_city', 'cairo', 'مدينة نصر', 'Nasr City', 30.0561, 31.3437, 30),
    DeliveryArea('roxy', 'cairo', 'روكسي', 'Roxy', 30.0905, 31.3224, 35),
    DeliveryArea(
        'alf_maskan', 'cairo', 'ألف مسكن', 'Alf Maskan', 30.1180, 31.3400, 40),
    DeliveryArea('ramses', 'cairo', 'رمسيس', 'Ramses', 30.0626, 31.2467, 45),
    DeliveryArea(
        'downtown', 'cairo', 'وسط البلد', 'Downtown', 30.0444, 31.2357, 50),
    DeliveryArea(
        'zamalek', 'cairo', 'الزمالك', 'Zamalek', 30.0626, 31.2197, 55),
    DeliveryArea('tagamoa', 'cairo', 'التجمع الخامس', 'Fifth Settlement',
        30.0074, 31.4913, 60),
    DeliveryArea('rehab', 'cairo', 'الرحاب', 'Al Rehab', 30.0635, 31.4920, 60),
    DeliveryArea('maadi', 'cairo', 'المعادي', 'Maadi', 29.9602, 31.2569, 65),
    DeliveryArea(
        'shorouk', 'cairo', 'الشروق', 'El Shorouk', 30.1215, 31.6026, 80),
    // ── Giza
    DeliveryArea('mohandessin', 'giza', 'المهندسين', 'Mohandessin', 30.0561,
        31.2003, 60),
    DeliveryArea('dokki', 'giza', 'الدقي', 'Dokki', 30.0383, 31.2108, 60),
    DeliveryArea('faisal', 'giza', 'فيصل', 'Faisal', 30.0131, 31.1665, 75),
    DeliveryArea('haram', 'giza', 'الهرم', 'Haram', 29.9870, 31.1313, 80),
    DeliveryArea(
        'zayed', 'giza', 'الشيخ زايد', 'Sheikh Zayed', 30.0131, 30.9890, 95),
    DeliveryArea(
        'october', 'giza', '6 أكتوبر', '6th of October', 29.9285, 30.9188, 110),
    // ── Qalyubia
    DeliveryArea('shubra_kheima', 'qalyubia', 'شبرا الخيمة', 'Shubra El Kheima',
        30.1286, 31.2422, 60),
    DeliveryArea('banha', 'qalyubia', 'بنها', 'Banha', 30.4660, 31.1848, 110),
    // ── Other governorates (same fee as the governorate)
    DeliveryArea('ismailia', 'ismailia', 'الإسماعيلية', 'Ismailia', 30.5965,
        32.2715, 140),
    DeliveryArea('suez', 'suez', 'السويس', 'Suez', 29.9668, 32.5498, 150),
    DeliveryArea(
        'mansoura', 'dakahlia', 'المنصورة', 'Mansoura', 31.0409, 31.3785, 150),
    DeliveryArea('tanta', 'gharbia', 'طنطا', 'Tanta', 30.7865, 31.0004, 150),
    DeliveryArea(
        'portsaid', 'portsaid', 'بورسعيد', 'Port Said', 31.2653, 32.3019, 170),
    DeliveryArea(
        'smouha', 'alexandria', 'سموحة', 'Smouha', 31.2156, 29.9427, 180),
    DeliveryArea('sidi_gaber', 'alexandria', 'سيدي جابر', 'Sidi Gaber', 31.2205,
        29.9420, 180),
    DeliveryArea(
        'stanley', 'alexandria', 'ستانلي', 'Stanley', 31.2330, 29.9460, 180),
  ];

  static DeliveryArea? areaById(String id) {
    for (final a in areas) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Area whose centre is closest to a map point.
  static DeliveryArea areaNearest(double lat, double lng) {
    var best = areas.first;
    var bd = double.infinity;
    for (final a in areas) {
      final d = _dist(lat, lng, a.lat, a.lng);
      if (d < bd) {
        bd = d;
        best = a;
      }
    }
    return best;
  }

  /// Area of a saved address (its stored id, or the nearest one for old addresses).
  static DeliveryArea areaOf(Address a) =>
      areaById(a.areaId) ?? areaNearest(a.lat, a.lng);

  /// Delivery pricing (area fee + free-delivery limit) of a saved address.
  static DeliveryZone zoneForAddress(Address a) => areaOf(a).deliveryZone;

  /// Areas whose name matches the search text.
  static List<DeliveryArea> searchAreas(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return [];
    return areas
        .where((a) => a.ar.contains(s) || a.en.toLowerCase().contains(s))
        .toList();
  }

  static const defaultCenter = (30.0561, 31.3437);

  static double _dist(double lat1, double lng1, double lat2, double lng2) {
    final dx = (lat1 - lat2);
    final dy = (lng1 - lng2) * math.cos(lat1 * math.pi / 180);
    return math.sqrt(dx * dx + dy * dy);
  }

  /// Reverse-geocode: nearest known landmark.
  static Place nearest(double lat, double lng) {
    Place best = places.first;
    var bd = double.infinity;
    for (final p in places) {
      final d = _dist(lat, lng, p.lat, p.lng);
      if (d < bd) {
        bd = d;
        best = p;
      }
    }
    return best;
  }

  /// Delivery pricing (area fee + free-delivery limit) for a map point.
  static DeliveryZone zoneAt(double lat, double lng) =>
      areaNearest(lat, lng).deliveryZone;

  static List<Place> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return [];
    return places
        .where((p) =>
            p.areaAr.contains(s) ||
            p.streetAr.contains(s) ||
            p.areaEn.toLowerCase().contains(s) ||
            p.streetEn.toLowerCase().contains(s))
        .toList();
  }
}
