import 'package:catalog_feature/catalog_feature.dart';
import 'package:catalog_feature/src/catalog/catalog_reducer.dart';
import 'package:catalog_feature/src/catalog/catalog_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sut = CatalogReducer();
  const overview = CatalogOverview(
    storeAddress: 'ул. Плехановская, 22',
    unreadNotifications: 3,
    categories: [CategoryTile(id: 'pork', title: 'Свинина', style: CategoryTileStyle.photo)],
  );

  test('появление экрана загружает каталог', () {
    expect(sut.reduce(const CatalogInProgress(), const CatalogAppeared()).$2, const LoadCatalog());
  });

  test('ошибка показывает сообщение, повтор — снова загрузка', () {
    final (failed, _) = sut.reduce(const CatalogInProgress(), const CatalogLoadFailed('Нет связи'));
    final (retrying, effect) = sut.reduce(failed, const CatalogRetried());

    expect(failed, isA<CatalogFailed>());
    expect(retrying, isA<CatalogInProgress>());
    expect(effect, const LoadCatalog());
  });

  test('раздел открывается с заголовком, чтобы он был виден до загрузки', () {
    final (_, effect) = sut.reduce(const CatalogReady(overview), CategoryTapped(overview.categories.single));

    expect(effect, const CatalogNavigation(ToCategory(categoryId: 'pork', title: 'Свинина')));
  });
}
