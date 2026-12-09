import 'package:flutter/material.dart';

import '../data/pack_data.dart';

enum ProductTag {
  none,
  freshDaily,
  offer,
  essential,
  backInStock,
  bestSeller,
  bogo,
  halfPrice,
  newItem
}

class Category {
  const Category(this.id, this.ar, this.en, this.icon, this.color, this.tint);
  final String id;
  final String ar;
  final String en;
  final IconData icon;
  final Color color;
  final Color tint;

  String name(bool isAr) => isAr ? ar : en;
  String get image => 'assets/images/categories/$id.png';
}

/// One way to buy a product (1 kg, 2 kg, bottle, carton ...).
/// See pack_data.dart. [value] = kilos for weighted products, otherwise how
/// many single items the pack holds (1 = the single item).
class PackOption {
  const PackOption(this.value, this.ar, this.en);
  final double value;
  final String ar;
  final String en;
  String label(bool isAr) => isAr ? ar : en;
}

class Product {
  const Product({
    required this.id,
    required this.category,
    required this.ar,
    required this.en,
    required this.unitAr,
    required this.unitEn,
    required this.price,
    this.oldPrice,
    this.tag = ProductTag.none,
    this.weighted = false,
    this.rating = 4.6,
    this.reviews = 120,
    this.stock = 60,
    this.shelfDays = 30,
    this.bestSeller = false,
    this.trending = false,
    this.family = false,
    this.bogo = false,
  });

  final String id;
  final String category;
  final String ar;
  final String en;
  final String unitAr;
  final String unitEn;
  final double price;
  final double? oldPrice;
  final ProductTag tag;

  /// Sold by weight (kg): the details page offers 1 / 1.5 / 2 kg.
  final bool weighted;
  final double rating;
  final int reviews;
  final int stock;
  final int shelfDays;
  final bool bestSeller;
  final bool trending;

  /// "Buy 3 and save 10%" family offer.
  final bool family;

  /// "Buy 1 get 1 free".
  final bool bogo;

  String name(bool isAr) => isAr ? ar : en;
  String unit(bool isAr) => isAr ? unitAr : unitEn;
  String get image => 'assets/images/products/$id.png';

  bool get hasDiscount => oldPrice != null && oldPrice! > price;
  int get discountPercent =>
      hasDiscount ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;
  bool get lowStock => stock <= 8;

  /// The ways this product can be bought (see pack_data.dart).
  List<PackOption> get packs => PackData.of(this);

  /// True when the customer must pick (kg / carton ...) before adding.
  bool get hasPackChoice => packs.length > 1;

  /// Value stored in the cart line for a pack: kilos for weighted products,
  /// null for the single item, items-per-pack for a carton.
  double? optionOf(PackOption pk) => normOption(pk.value);

  double? normOption(double? o) =>
      weighted ? (o ?? 1) : (o == null || o <= 1 ? null : o);
}

/// Second level under a [Category] (e.g. Grocery > Rice).
/// Image: assets/images/subcategories/<id>.png
class SubCategory {
  const SubCategory(this.id, this.categoryId, this.ar, this.en);
  final String id;
  final String categoryId;
  final String ar;
  final String en;

  String name(bool isAr) => isAr ? ar : en;
  String get image => 'assets/images/subcategories/$id.png';
}

/// Brand / company filter inside a sub-category.
/// Logo: assets/images/brands/<id>.png
class Brand {
  const Brand(this.id, this.ar, this.en);
  final String id;
  final String ar;
  final String en;

  String name(bool isAr) => isAr ? ar : en;
  String get image => 'assets/images/brands/$id.png';
}

class BundleItem {
  const BundleItem(this.productId, this.qty);
  final String productId;
  final int qty;
}

class Bundle {
  const Bundle({
    required this.id,
    required this.ar,
    required this.en,
    required this.descAr,
    required this.descEn,
    required this.badgeAr,
    required this.badgeEn,
    required this.price,
    required this.items,
    required this.color,
    required this.tint,
    this.deliveryDiscount = 10,
  });
  final String id;
  final String ar;
  final String en;
  final String descAr;
  final String descEn;
  final String badgeAr;
  final String badgeEn;
  final double price;
  final List<BundleItem> items;
  final Color color;
  final Color tint;

  /// EGP taken off the delivery fee of an order that contains this package.
  /// (Offers are NOT free delivery: they get a small discount, 5 - 20 EGP.)
  final double deliveryDiscount;

  String name(bool isAr) => isAr ? ar : en;
  String desc(bool isAr) => isAr ? descAr : descEn;
  String badge(bool isAr) => isAr ? badgeAr : badgeEn;
}

enum CouponType { percent, fixed, freeShipping }

class Coupon {
  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    required this.minOrder,
    required this.descAr,
    required this.descEn,
    this.maxDiscount,
  });
  final String code;
  final CouponType type;
  final double value;
  final double minOrder;
  final double? maxDiscount;
  final String descAr;
  final String descEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}

abstract class CatalogRepository {
  List<Category> get categories;
  List<Product> get products;
  List<Bundle> get bundles;
  List<Coupon> get coupons;

  Product? byId(String id);
  List<Product> byCategory(String categoryId);
  List<Product> search(String query);
  List<Product> get bestSellers;
  List<Product> get trending;
  List<Product> get flashDeals;
  List<Product> get halfPrice;
  List<Product> get bogoDeals;
  List<Product> similarTo(Product p, {int limit = 8});
  Coupon? couponByCode(String code);
  Category? categoryById(String id);

  // ── sub-categories & brands
  List<SubCategory> subCategoriesOf(String categoryId);
  SubCategory? subCategoryById(String id);
  List<Product> bySubCategory(String subCategoryId);

  /// Brands that actually have products in this sub-category.
  List<Brand> brandsOf(String subCategoryId);
  Brand? brandOf(Product p);
  List<Product> topOfCategory(String categoryId, {int limit = 8});

  String description(Product p, bool isAr);
  List<(String, String)> nutrition(Product p);
}
