enum Substitution { replace, call, remove }

class CartLine {
  CartLine({
    required this.productId,
    this.option,
    this.qty = 1,
    this.sub = Substitution.replace,
  });

  final String productId;

  /// Weight in kg for weighted products (1, 1.5, 2). null = default pack.
  final double? option;
  int qty;
  Substitution sub;

  String get key => '$productId|${option ?? 0}';

  Map<String, dynamic> toJson() => {
        'p': productId,
        'o': option,
        'q': qty,
        's': sub.name,
      };

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
        productId: j['p'] as String,
        option: (j['o'] as num?)?.toDouble(),
        qty: j['q'] as int,
        sub: Substitution.values.firstWhere(
          (e) => e.name == j['s'],
          orElse: () => Substitution.replace,
        ),
      );
}

class CartState {
  CartState({List<CartLine>? lines, this.couponCode, Map<String, int>? bundles})
      : lines = lines ?? [],
        bundles = bundles ?? {};
  final List<CartLine> lines;
  String? couponCode;

  /// Offer packages in the cart: bundle id -> how many packages.
  /// A package is sold as one sealed unit (its contents cannot be edited),
  /// the customer can only add the whole package again or remove it.
  final Map<String, int> bundles;
}

abstract class CartRepository {
  CartState load();
  Future<void> save(CartState state);
}
