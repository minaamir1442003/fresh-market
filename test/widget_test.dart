import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_market/core/l10n/app_strings.dart';
import 'package:fresh_market/features/catalog/data/catalog_repository_impl.dart';

void main() {
  test('every product has a name in both languages', () {
    final catalog = CatalogRepositoryImpl();
    expect(catalog.products.length, greaterThan(50));
    for (final p in catalog.products) {
      expect(p.ar.isNotEmpty && p.en.isNotEmpty, true, reason: p.id);
    }
  });

  test('translations resolve (not returning the raw key)', () {
    for (final k in ['app_name', 'nav_home', 'checkout', 'place_order']) {
      expect(AppStrings.get(k, 'ar'), isNot(k));
      expect(AppStrings.get(k, 'en'), isNot(k));
    }
  });

  test('search finds eggs in Arabic and English', () {
    final catalog = CatalogRepositoryImpl();
    expect(catalog.search('بيض').isNotEmpty, true);
    expect(catalog.search('eggs').isNotEmpty, true);
  });
}
