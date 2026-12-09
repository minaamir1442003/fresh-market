import '../../../core/utils/ext.dart';
import '../domain/catalog.dart';
import 'catalog_data.dart';
import 'catalog_taxonomy.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl() {
    for (final p in CatalogData.products) {
      _byId[p.id] = p;
    }
  }

  final Map<String, Product> _byId = {};

  @override
  List<Category> get categories => CatalogData.categories;
  @override
  List<Product> get products => CatalogData.products;
  @override
  List<Bundle> get bundles => CatalogData.bundles;
  @override
  List<Coupon> get coupons => CatalogData.coupons;

  @override
  Product? byId(String id) => _byId[id];

  @override
  Category? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  List<Product> byCategory(String categoryId) =>
      products.where((p) => p.category == categoryId).toList();
  // ───────────── sub-categories & brands ─────────────
  @override
  List<SubCategory> subCategoriesOf(String categoryId) =>
      CatalogTaxonomy.subCategories
          .where((s) => s.categoryId == categoryId)
          .toList();

  @override
  SubCategory? subCategoryById(String id) {
    for (final s in CatalogTaxonomy.subCategories) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  List<Product> bySubCategory(String subCategoryId) => products
      .where((p) => CatalogTaxonomy.productMap[p.id]?.$1 == subCategoryId)
      .toList();

  @override
  Brand? brandOf(Product p) {
    final id = CatalogTaxonomy.productMap[p.id]?.$2;
    if (id == null) return null;
    for (final b in CatalogTaxonomy.brands) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  List<Brand> brandsOf(String subCategoryId) {
    final ids = <String>{};
    for (final p in bySubCategory(subCategoryId)) {
      final b = CatalogTaxonomy.productMap[p.id]?.$2;
      if (b != null) ids.add(b);
    }
    return CatalogTaxonomy.brands.where((b) => ids.contains(b.id)).toList();
  }

  @override
  List<Product> topOfCategory(String categoryId, {int limit = 8}) {
    final l = byCategory(categoryId)
      ..sort((a, b) => b.reviews.compareTo(a.reviews));
    return l.take(limit).toList();
  }

  @override
  List<Product> search(String query) {
    final q = normalizeSearch(query);
    if (q.isEmpty) return [];
    final words = q.split(RegExp(r'\s+'));
    final res = <(Product, int)>[];
    for (final p in products) {
      final hay = '${normalizeSearch(p.ar)} ${p.en.toLowerCase()} '
          '${normalizeSearch(categoryById(p.category)?.ar ?? '')} '
          '${(categoryById(p.category)?.en ?? '').toLowerCase()}';
      if (words.every(hay.contains)) {
        final starts = normalizeSearch(p.ar).startsWith(q) ||
            p.en.toLowerCase().startsWith(q);
        res.add((p, starts ? 0 : 1));
      }
    }
    res.sort((a, b) => a.$2.compareTo(b.$2));
    return res.map((e) => e.$1).toList();
  }

  @override
  List<Product> get bestSellers => products.where((p) => p.bestSeller).toList();
  @override
  List<Product> get trending => products.where((p) => p.trending).toList();
  @override
  List<Product> get flashDeals => products
      .where((p) => p.hasDiscount && p.tag != ProductTag.halfPrice)
      .toList();
  @override
  List<Product> get halfPrice =>
      products.where((p) => p.tag == ProductTag.halfPrice).toList();
  @override
  List<Product> get bogoDeals => products.where((p) => p.bogo).toList();

  @override
  List<Product> similarTo(Product p, {int limit = 8}) => products
      .where((x) => x.category == p.category && x.id != p.id)
      .take(limit)
      .toList();

  @override
  Coupon? couponByCode(String code) {
    final c = code.trim().toUpperCase();
    for (final x in coupons) {
      if (x.code == c) return x;
    }
    return null;
  }

  // ───────────── generated copy ─────────────
  static const _descAr = {
    'produce':
        'طازج من المزرعة ومنتقى بعناية يومياً، مغسول ومعبأ بطريقة صحية للحفاظ على الطعم والقيمة الغذائية.',
    'dairy':
        'منتج ألبان طازج يخضع لأعلى معايير الجودة والتبريد، ويصلك محفوظاً في درجة الحرارة المناسبة.',
    'meat':
        'لحوم ودواجن مبردة مذبوحة طبقاً للشريعة الإسلامية ومغلفة آلياً، بدون أي مواد حافظة.',
    'grocery':
        'من أساسيات المطبخ المصري، جودة ثابتة وسعر مناسب لكل بيت، وصلاحية طويلة.',
    'oils':
        'زيوت وسمن عالية الجودة مناسبة للطبخ والقلي والتحمير، معبأة في عبوات محكمة الغلق.',
    'bakery':
        'مخبوزات وحلويات طازجة تُجهز يومياً، مغلفة بعناية لتصلك بنفس الطعم الطازج.',
    'snacks':
        'سناكس وشوكولاتة بأشهر الماركات، مثالية للسهرات والرحلات والأطفال.',
    'drinks':
        'مشروبات ومياه باردة ومنعشة من أشهر الماركات، معبأة ومحفوظة بطريقة آمنة.',
    'pasta':
        'مكرونة وحبوب من أجود الأنواع، تتحمل الطهي ولا تلزق، مناسبة لجميع الوصفات.',
  };
  static const _descEn = {
    'produce':
        'Farm-fresh and hand-picked daily, washed and packed hygienically to keep the taste and nutrition.',
    'dairy':
        'Fresh dairy under the highest quality and cold-chain standards, delivered at the right temperature.',
    'meat':
        'Chilled halal meat and poultry, machine-packed with no preservatives.',
    'grocery':
        'An Egyptian kitchen essential. Consistent quality, fair price and a long shelf life.',
    'oils':
        'High-quality oils and ghee suited to cooking and frying, sealed tight.',
    'bakery': 'Fresh bakery and sweets prepared daily and wrapped with care.',
    'snacks':
        'Snacks and chocolate from the top brands. Perfect for movie nights and kids.',
    'drinks': 'Cold, refreshing drinks and water from the best-known brands.',
    'pasta':
        'Premium pasta and grains that hold their shape and suit every recipe.',
  };

  @override
  String description(Product p, bool isAr) =>
      (isAr ? _descAr : _descEn)[p.category] ??
      (isAr ? _descAr['grocery']! : _descEn['grocery']!);

  // value pairs: (label key, value) per 100 g
  static const _nutrition = <String, List<(String, String)>>{
    'produce': [
      ('nut_cal', '35'),
      ('nut_protein', '1.5'),
      ('nut_carbs', '7'),
      ('nut_fat', '0.3')
    ],
    'dairy': [
      ('nut_cal', '64'),
      ('nut_protein', '3.4'),
      ('nut_carbs', '4.8'),
      ('nut_fat', '3.6')
    ],
    'meat': [
      ('nut_cal', '165'),
      ('nut_protein', '25'),
      ('nut_carbs', '0'),
      ('nut_fat', '6')
    ],
    'grocery': [
      ('nut_cal', '340'),
      ('nut_protein', '9'),
      ('nut_carbs', '70'),
      ('nut_fat', '1.5')
    ],
    'oils': [
      ('nut_cal', '884'),
      ('nut_protein', '0'),
      ('nut_carbs', '0'),
      ('nut_fat', '100')
    ],
    'bakery': [
      ('nut_cal', '290'),
      ('nut_protein', '8'),
      ('nut_carbs', '52'),
      ('nut_fat', '5')
    ],
    'snacks': [
      ('nut_cal', '520'),
      ('nut_protein', '6'),
      ('nut_carbs', '58'),
      ('nut_fat', '30')
    ],
    'drinks': [
      ('nut_cal', '42'),
      ('nut_protein', '0'),
      ('nut_carbs', '10.6'),
      ('nut_fat', '0')
    ],
    'pasta': [
      ('nut_cal', '350'),
      ('nut_protein', '12'),
      ('nut_carbs', '72'),
      ('nut_fat', '1.5')
    ],
  };

  @override
  List<(String, String)> nutrition(Product p) =>
      _nutrition[p.category] ?? _nutrition['grocery']!;
}
