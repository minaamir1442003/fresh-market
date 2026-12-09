import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../address/domain/delivery_zone.dart';
import '../../catalog/domain/catalog.dart';
import '../domain/cart.dart';

enum CouponResult { applied, invalid, minOrder }

/// Cart state + all price maths (bogo, family offer, bundles, coupon, delivery).
/// Most packages of the same offer one order can contain.
const int kMaxBundleQty = 5;

class CartController extends ChangeNotifier {
  CartController(this._repo, this._catalog);
  final CartRepository _repo;
  final CatalogRepository _catalog;

  CartState _state = CartState();

  List<CartLine> get lines => List.unmodifiable(_state.lines);
  bool get isEmpty => _state.lines.isEmpty && _state.bundles.isEmpty;
  String? get couponCode => _state.couponCode;

  /// Offer packages in the cart (bundle + how many times it was added).
  List<({Bundle bundle, int qty})> get bundleLines => [
        for (final e in _state.bundles.entries)
          if (_bundleById(e.key) != null)
            (bundle: _bundleById(e.key)!, qty: e.value),
      ];

  void load() {
    _state = _repo.load();
    // drop products / bundles that no longer exist
    _state.lines.removeWhere((l) => _catalog.byId(l.productId) == null);
    _state.bundles.removeWhere((id, _) => _bundleById(id) == null);
    notifyListeners();
  }

  Bundle? _bundleById(String id) {
    for (final b in _catalog.bundles) {
      if (b.id == id) return b;
    }
    return null;
  }

  void _commit() {
    _repo.save(_state);
    notifyListeners();
  }

  // ───────────── queries ─────────────
  int get itemCount =>
      _state.lines.fold(0, (a, l) => a + l.qty) +
      _state.bundles.values.fold(0, (a, n) => a + n);
  int get lineCount => _state.lines.length + _state.bundles.length;

  CartLine? lineByKey(String key) {
    for (final l in _state.lines) {
      if (l.key == key) return l;
    }
    return null;
  }

  int qtyOf(String productId, {double? option}) =>
      lineByKey('$productId|${option ?? 0}')?.qty ?? 0;

  /// Key of the first cart line of this product (any weight), or null.
  String? firstKeyOfProduct(String productId) {
    for (final l in _state.lines) {
      if (l.productId == productId) return l.key;
    }
    return null;
  }

  /// How many cart lines this product has (e.g. 1 kg and 2 kg = 2 lines).
  int lineCountOfProduct(String productId) =>
      _state.lines.where((l) => l.productId == productId).length;

  int totalQtyOfProduct(String productId) => _state.lines
      .where((l) => l.productId == productId)
      .fold(0, (a, l) => a + l.qty);

  // ───────────── mutations ─────────────
  /// Units of [productId] that can still be added (stock minus what is in the cart).
  /// [exclude] = units of the line being changed, which do not count against it.
  /// Stock is counted in single items: a carton of 12 uses 12 of the stock.
  int _cost(Product p, double? option) =>
      p.weighted ? 1 : (option ?? 1).round().clamp(1, 100000);

  int _unitsInCart(Product p) => _state.lines
      .where((l) => l.productId == p.id)
      .fold(0, (a, l) => a + l.qty * _cost(p, l.option));

  /// [exclude] = single items of the line being changed.
  int _room(String productId, {int exclude = 0}) {
    final p = _catalog.byId(productId);
    if (p == null) return 0;
    return p.stock - (_unitsInCart(p) - exclude);
  }

  /// Adds [qty] units. Returns false when the stock did not allow all of them.
  bool add(Product p, {double? option, int qty = 1}) {
    final fit = _room(p.id) ~/ _cost(p, option);
    final q = qty < fit ? qty : fit;
    if (q <= 0) return false;
    final key = '${p.id}|${option ?? 0}';
    final l = lineByKey(key);
    if (l != null) {
      l.qty += q;
    } else {
      _state.lines.add(CartLine(productId: p.id, option: option, qty: q));
    }
    _commit();
    return q == qty;
  }

  /// Sets the EXACT quantity of one product line (adds it, changes it, or
  /// removes it when [qty] is 0). Never goes above the product's stock;
  /// returns false when it had to stop at the stock limit.
  bool setProductQty(Product p, int qty, {double? option}) {
    final l = lineByKey('${p.id}|${option ?? 0}');
    final cost = _cost(p, option);
    final fit = _room(p.id, exclude: (l?.qty ?? 0) * cost) ~/ cost;
    var q = qty > fit ? fit : qty;
    if (q < 0) q = 0;
    if (l == null) {
      if (q > 0)
        _state.lines.add(CartLine(productId: p.id, option: option, qty: q));
    } else if (q <= 0) {
      _state.lines.remove(l);
    } else {
      l.qty = q;
    }
    _commit();
    return q == qty;
  }

  void addMany(Map<String, int> items) {
    for (final e in items.entries) {
      final p = _catalog.byId(e.key);
      if (p == null) continue;
      final room = _room(p.id);
      final q = e.value < room ? e.value : room;
      if (q <= 0) continue;
      final l = lineByKey('${p.id}|0');
      if (l != null) {
        l.qty += q;
      } else {
        _state.lines.add(CartLine(productId: p.id, qty: q));
      }
    }
    _commit();
  }

  /// Changes a cart line quantity (0 removes it). Returns false when the
  /// product's stock stopped the change.
  bool setQty(String key, int qty) {
    final l = lineByKey(key);
    if (l == null) return false;
    if (qty <= 0) {
      _state.lines.remove(l);
      _commit();
      return true;
    }
    final p = _catalog.byId(l.productId);
    final cost = p == null ? 1 : _cost(p, l.option);
    final fit = _room(l.productId, exclude: l.qty * cost) ~/ cost;
    var q = qty > fit ? fit : qty;
    if (q < 1) q = 1;
    l.qty = q;
    _commit();
    return q == qty;
  }

  bool increment(String key) => setQty(key, (lineByKey(key)?.qty ?? 0) + 1);
  void decrement(String key) => setQty(key, (lineByKey(key)?.qty ?? 1) - 1);
  void remove(String key) => setQty(key, 0);

  void setSubstitution(String key, Substitution s) {
    final l = lineByKey(key);
    if (l == null) return;
    l.sub = s;
    _commit();
  }

  void clear() {
    _state = CartState();
    _commit();
  }

  // ───────────── offer packages ─────────────
  int bundleQty(String bundleId) => _state.bundles[bundleId] ?? 0;

  /// Adds ONE more package. Its products stay sealed together in the cart.
  bool addBundle(Bundle b) => incrementBundle(b.id);

  void setBundleQty(String bundleId, int qty) {
    if (_bundleById(bundleId) == null) return;
    if (qty <= 0) {
      _state.bundles.remove(bundleId);
    } else {
      _state.bundles[bundleId] = qty.clamp(1, kMaxBundleQty);
    }
    _commit();
  }

  /// One more package; false when [kMaxBundleQty] packages are already in the cart.
  bool incrementBundle(String bundleId) {
    final n = bundleQty(bundleId);
    if (n >= kMaxBundleQty) return false;
    setBundleQty(bundleId, n + 1);
    return true;
  }

  void decrementBundle(String bundleId) =>
      setBundleQty(bundleId, bundleQty(bundleId) - 1);
  void removeBundle(String bundleId) => setBundleQty(bundleId, 0);

  // ───────────── money ─────────────
  double lineTotal(CartLine l) {
    final p = _catalog.byId(l.productId);
    if (p == null) return 0;
    final base = p.price * (l.option ?? 1);
    final paid = p.bogo ? (l.qty + 1) ~/ 2 : l.qty;
    var t = base * paid;
    if (p.family && !p.bogo && l.qty >= 3) t *= .9;
    return double.parse(t.toStringAsFixed(2));
  }

  /// Price of ONE package if its products were bought one by one.
  double bundleFullPrice(Bundle b) {
    var full = 0.0;
    for (final i in b.items) {
      full += (_catalog.byId(i.productId)?.price ?? 0) * i.qty;
    }
    return full;
  }

  /// Subtotal = single products + every package at its full (un-discounted)
  /// price; the package discount is shown separately as [bundleSavings].
  double get subtotal {
    var t = _state.lines.fold(0.0, (a, l) => a + lineTotal(l));
    for (final e in bundleLines) {
      t += bundleFullPrice(e.bundle) * e.qty;
    }
    return double.parse(t.toStringAsFixed(2));
  }

  /// What the customer saves by buying packages instead of single products.
  double get bundleSavings {
    var s = 0.0;
    for (final e in bundleLines) {
      final full = bundleFullPrice(e.bundle);
      if (full > e.bundle.price) s += (full - e.bundle.price) * e.qty;
    }
    return double.parse(s.toStringAsFixed(2));
  }

  /// Delivery discount that comes with the offer packages in the cart: the
  /// biggest one among them (it does not stack, and it never makes delivery free).
  double get bundleDeliveryDiscount {
    var d = 0.0;
    for (final e in bundleLines) {
      if (e.bundle.deliveryDiscount > d) d = e.bundle.deliveryDiscount;
    }
    return d;
  }

  Coupon? get coupon => _state.couponCode == null
      ? null
      : _catalog.couponByCode(_state.couponCode!);

  bool get couponActive {
    final c = coupon;
    return c != null && (subtotal - bundleSavings) >= c.minOrder;
  }

  double get couponDiscount {
    final c = coupon;
    if (c == null || !couponActive) return 0;
    final base = subtotal - bundleSavings;
    switch (c.type) {
      case CouponType.percent:
        final d = base * c.value / 100;
        return c.maxDiscount == null
            ? d
            : d.clamp(0, c.maxDiscount!).toDouble();
      case CouponType.fixed:
        return c.value.clamp(0, base).toDouble();
      case CouponType.freeShipping:
        return 0;
    }
  }

  double get discount => bundleSavings + couponDiscount;

  bool get freeShippingCoupon =>
      couponActive && coupon!.type == CouponType.freeShipping;

  // Delivery pricing depends on the selected address (see DeliveryZones).
  double _zoneFee = DeliveryZones.defaultZone.fee;

  /// Delivery fee of the selected area.
  double get zoneFee => _zoneFee;

  void setDeliveryZone(DeliveryZone z) {
    if (z.fee == _zoneFee) return;
    _zoneFee = z.fee;
    notifyListeners();
  }

  /// Delivery fee before the offer-package discount.
  double get _baseDeliveryFee {
    if (isEmpty) return 0;
    if (freeShippingCoupon) return 0;
    // No free-delivery-by-amount rule: the area fee always applies
    // (only a free-shipping coupon removes it).
    return _zoneFee;
  }

  /// Offer discount actually taken off the delivery fee (0 when delivery is already free).
  double get deliveryDiscount {
    final base = _baseDeliveryFee;
    if (base <= 0) return 0;
    return bundleDeliveryDiscount.clamp(0, base).toDouble();
  }

  /// Delivery fee to pay (area fee minus the offer discount).
  double get deliveryFee => _baseDeliveryFee - deliveryDiscount;

  double get total =>
      (subtotal - discount + deliveryFee).clamp(0, double.infinity).toDouble();

  bool get meetsMinOrder => subtotal >= AppConfig.minOrder;

  CouponResult applyCoupon(String code) {
    final c = _catalog.couponByCode(code);
    if (c == null) return CouponResult.invalid;
    if ((subtotal - bundleSavings) < c.minOrder) return CouponResult.minOrder;
    _state.couponCode = c.code;
    _commit();
    return CouponResult.applied;
  }

  void removeCoupon() {
    _state.couponCode = null;
    _commit();
  }
}
