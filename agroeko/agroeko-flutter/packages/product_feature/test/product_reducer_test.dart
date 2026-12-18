import 'package:flutter_test/flutter_test.dart';
import 'package:product_feature/product_feature.dart';
import 'package:product_feature/src/presentation/product_reducer.dart';
import 'package:product_feature/src/presentation/product_state.dart';

import 'fixtures.dart';

void main() {
  const sut = ProductReducer();

  test('появление экрана загружает товар по id', () {
    final (state, effect) = sut.reduce(const ProductInProgress('shank'), const ProductAppeared());

    expect(state, isA<ProductInProgress>());
    expect(effect, const LoadProduct('shank'));
  });

  test('после загрузки выбрана первая упаковка', () {
    final (state, _) = sut.reduce(const ProductInProgress('shank'), ProductLoaded(shank()));

    expect((state as ProductReady).selectedPackageId, 'vacuum');
  });

  test('товар без упаковок — выбора нет', () {
    final (state, _) = sut.reduce(const ProductInProgress('goulash'), ProductLoaded(goulash));

    expect((state as ProductReady).selectedPackageId, isNull);
  });

  test('выбор упаковки сохраняется, фото — тоже', () {
    final (withPhoto, _) = sut.reduce(ProductReady(shank()), const PhotoChanged(1));
    final (state, _) = sut.reduce(withPhoto, const PackageSelected('box'));

    expect((state as ProductReady).selectedPackageId, 'box');
    expect(state.photoIndex, 1);
  });

  test('неизвестная упаковка игнорируется', () {
    final initial = ProductReady(shank());

    final (state, _) = sut.reduce(initial, const PackageSelected('pallet'));

    expect(state, same(initial));
  });

  test('плашка акции ведёт на страницу акции', () {
    final (_, effect) = sut.reduce(ProductReady(goulash), const PromotionTapped());

    expect(effect, const ProductNavigation(ToPromotion('neck-week')));
  });

  test('без акции нажатие на плашку ничего не делает', () {
    final (_, effect) = sut.reduce(ProductReady(shank()), const PromotionTapped());

    expect(effect, isNull);
  });

  test('«Наличие в других магазинах» передаёт id товара', () {
    final (_, effect) = sut.reduce(ProductReady(shank()), const OtherStoresTapped());

    expect(effect, const ProductNavigation(ToStoresAvailability('shank')));
  });

  test('ошибка загрузки и повтор', () {
    final (failed, _) = sut.reduce(const ProductInProgress('shank'), const ProductLoadFailed('Товар не найден'));
    final (retrying, effect) = sut.reduce(failed, const ProductRetried());

    expect(failed, isA<ProductFailed>().having((s) => s.message, 'message', 'Товар не найден'));
    expect(retrying, isA<ProductInProgress>());
    expect(effect, const LoadProduct('shank'));
  });
}
