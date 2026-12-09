import '../domain/catalog.dart';

/// How each product can be bought: 1 kg / 2 kg / 3 kg, bottle / carton,
/// piece / carton ...
///
/// This is the ONLY place to edit when you want to change the choices shown in
/// the "add to cart" sheet and on the product page.
///
/// * weighted products (kg)  -> value = kilos (1, 2, 3 ...)
/// * other products          -> value = how many single items the pack holds
///                              (1 = the single item, 12 = a carton of 12 ...)
///
/// A product with ONE choice (or none) is added directly, with no sheet.
class PackData {
  PackData._();

  static List<PackOption> of(Product p) {
    final special = _byId[p.id];
    if (special != null) return special;
    if (p.weighted) return p.category == 'meat' ? _kgMeat : _kgFresh;
    return _byCategory[p.category] ?? const [];
  }

  // ── weights ──
  static const _kgFresh = <PackOption>[
    PackOption(1, '1 كجم', '1 kg'),
    PackOption(2, '2 كجم', '2 kg'),
    PackOption(3, '3 كجم', '3 kg'),
  ];
  // chicken / meat: 1 kg or 2 kg
  static const _kgMeat = <PackOption>[
    PackOption(1, '1 كجم', '1 kg'),
    PackOption(2, '2 كجم', '2 kg'),
  ];

  // ── single item + carton ──
  static List<PackOption> _carton(String ar, String en, int n) => [
        PackOption(1, ar, en),
        PackOption(n.toDouble(), 'كرتونة', 'Carton'),
      ];

  static final _piece = _carton('قطعة', 'Piece', 12);

  /// Default choices per category (for products that are not sold by weight).
  static final Map<String, List<PackOption>> _byCategory = {
    'dairy': _carton('علبة', 'Pack', 12),
    'oils': _carton('زجاجة', 'Bottle', 6),
    'grocery': _piece,
    'pasta': _carton('قطعة', 'Piece', 20),
    'snacks': _carton('قطعة', 'Piece', 24),
    'drinks': _carton('زجاجة', 'Bottle', 12),
    // produce / meat / bakery: single choice -> added directly
  };

  /// Per-product choices (they win over the category default).
  static final Map<String, List<PackOption>> _byId = {
    // dairy
    'milk_juhayna': _carton('إزازة', 'Bottle', 12),
    'milk_almarai': _carton('إزازة', 'Bottle', 12),
    'milk_half': _carton('إزازة', 'Bottle', 12),
    'eggs_12': _carton('علبة', 'Pack', 6),
    'eggs_white_30': _carton('طبق', 'Tray', 6),
    'eggs_red_30': _carton('طبق', 'Tray', 6),
    // grocery
    'rice_5kg': _carton('كيس', 'Bag', 4),
    // snacks
    'oreo': _carton('قطعة', 'Piece', 12),
    'nuts_mix': _carton('قطعة', 'Piece', 12),
    'popcorn': _carton('قطعة', 'Piece', 12),
    // drinks
    'water_1_5': _carton('زجاجة', 'Bottle', 6),
    'water_6': _carton('زجاجة', 'Bottle', 3),
    'energy': _carton('علبة', 'Can', 24),
    // bakery (packed items only; fresh bread has no choices)
    'toast': _piece,
    'tea_cake': _piece,
    'croissant': _piece,
    'swiss_roll': _piece,
  };
}
