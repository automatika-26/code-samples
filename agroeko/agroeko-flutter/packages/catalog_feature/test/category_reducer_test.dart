import 'package:catalog_feature/catalog_feature.dart';
import 'package:catalog_feature/src/category/category_reducer.dart';
import 'package:catalog_feature/src/category/category_state.dart';
import 'package:catalog_feature/src/domain/product_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  const sut = CategoryReducer();
  const header = CategoryHeader(id: 'pork', title: 'Свинина');
  CategoryReady ready([ProductFilter filter = const ProductFilter()]) =>
      CategoryReady(header, listing: pork, filter: filter);

  test('появление экрана загружает раздел по его id', () {
    final (state, effect) = sut.reduce(const CategoryInProgress(header), const CategoryAppeared());

    expect(state, isA<CategoryInProgress>());
    expect(effect, const LoadCategory('pork'));
  });

  test('загруженный раздел показывается без фильтров', () {
    final (state, _) = sut.reduce(const CategoryInProgress(header), CategoryLoaded(pork));

    expect(state, isA<CategoryReady>().having((s) => s.filter, 'filter', const ProductFilter()));
  });

  test('выбор подраздела пересчитывает список', () {
    final (state, effect) = sut.reduce(ready(), const SubcategorySelected('boneless'));

    expect((state as CategoryReady).visibleProducts.map((p) => p.id), ['goulash']);
    expect(effect, isNull);
  });

  test('«Все» снимает выбор подраздела', () {
    final (state, _) = sut.reduce(ready(const ProductFilter(subcategoryId: 'boneless')), const SubcategorySelected(null));

    expect((state as CategoryReady).filter.subcategoryId, isNull);
  });

  test('сортировка переключается туда и обратно', () {
    final (once, _) = sut.reduce(ready(), const SortToggled());
    final (twice, _) = sut.reduce(once, const SortToggled());

    expect((once as CategoryReady).filter.sort, SortOrder.expensiveFirst);
    expect((twice as CategoryReady).filter.sort, SortOrder.cheapFirst);
  });

  test('сброс фильтров сохраняет сортировку', () {
    const filtered = ProductFilter(subcategoryId: 'mince', sort: SortOrder.expensiveFirst, onlyOnSale: true);

    final (state, _) = sut.reduce(ready(filtered), const FiltersReset());

    expect((state as CategoryReady).filter, const ProductFilter(sort: SortOrder.expensiveFirst));
  });

  test('фильтры до загрузки ничего не меняют', () {
    const initial = CategoryInProgress(header);

    final (state, effect) = sut.reduce(initial, const InStockToggled());

    expect(state, same(initial));
    expect(effect, isNull);
  });

  test('нажатие на товар ведёт в карточку', () {
    final (_, effect) = sut.reduce(ready(), const ProductTapped('shank'));

    expect(effect, const CategoryNavigation(ToProduct('shank')));
  });
  test('«назад» и поиск — намерения, которые reducer превращает в переходы', () {
    expect(sut.reduce(ready(), const CategoryBackTapped()).$2, const CategoryNavigation(CatalogBack()));
    expect(sut.reduce(ready(), const CategorySearchTapped()).$2, const CategoryNavigation(ToSearch()));
  });
}
