import 'package:catalog_feature/src/domain/product_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  List<String> ids(ProductFilter filter) => [for (final p in filter.apply(pork.products)) p.id];

  test('по умолчанию: все товары, сначала в наличии и дешевле', () {
    expect(ids(const ProductFilter()), ['goulash', 'knuckle', 'shank', 'loin-ribs', 'belly']);
  });

  test('«Сначала дороже» меняет порядок, но отсутствующие остаются в конце', () {
    expect(ids(const ProductFilter(sort: SortOrder.expensiveFirst)), ['loin-ribs', 'shank', 'knuckle', 'goulash', 'belly']);
  });

  test('подраздел оставляет только свои товары', () {
    expect(ids(const ProductFilter(subcategoryId: 'boneless')), ['goulash']);
  });

  test('«В наличии» и «Акция» сочетаются', () {
    expect(ids(const ProductFilter(onlyInStock: true)), isNot(contains('belly')));
    expect(ids(const ProductFilter(onlyOnSale: true, subcategoryId: 'bone-in')), ['loin-ribs']);
  });

  test('при равной цене сохраняется порядок сервера', () {
    final a = product('a', price: 100);
    final b = product('b', price: 100);

    expect(const ProductFilter().apply([b, a]).map((p) => p.id), ['b', 'a']);
  });

  test('скидка округляется до целого процента', () {
    expect(loinRibs.discountPercent, 15);
    expect(goulash.discountPercent, 20);
    expect(knuckle.discountPercent, isNull);
  });
}
