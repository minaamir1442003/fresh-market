import '../../../core/services/storage_service.dart';
import '../domain/cart.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._s);
  final StorageService _s;

  @override
  CartState load() {
    final m = _s.readMap('cart');
    if (m == null) return CartState();
    return CartState(
      lines: ((m['lines'] as List?) ?? [])
          .map((e) => CartLine.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      couponCode: m['coupon'] as String?,
      bundles: {
        // Older versions stored a plain list of ids (items were merged into
        // the lines), those entries are ignored; new ones are {id, n}.
        for (final e in (m['bundles'] as List?) ?? const [])
          if (e is Map && e['id'] is String && (e['n'] as num? ?? 0) > 0)
            e['id'] as String: (e['n'] as num).toInt(),
      },
    );
  }

  @override
  Future<void> save(CartState s) => _s.writeJson('cart', {
        'lines': s.lines.map((e) => e.toJson()).toList(),
        'coupon': s.couponCode,
        'bundles': [
          for (final e in s.bundles.entries) {'id': e.key, 'n': e.value}
        ],
      });
}
