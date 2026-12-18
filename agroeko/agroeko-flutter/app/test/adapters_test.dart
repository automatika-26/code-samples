import 'package:agroeco_app/src/adapters/catalog_api_loaders.dart';
import 'package:agroeco_app/src/adapters/home_api_loader.dart';
import 'package:agroeco_app/src/adapters/product_api_loader.dart';
import 'package:catalog_feature/catalog_feature.dart';
import 'package:demo_server/demo_server.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_feature/home_feature.dart';
import 'package:loyalty_api/loyalty_api.dart';
import 'package:product_feature/product_feature.dart' show ProductLoadException, StorageKind;

void main() {
  group('с демо-сервером', () {
    const api = DemoLoyaltyApi();

    test('главная: адрес ближайшего магазина и баннер с товаром', () async {
      final home = await const HomeApiLoader(api).load();

      expect(home.nearestStoreAddress, 'ул. Плехановская, 22');
      expect(home.card.bonusBalance, 1250);
      expect(home.promotions.first.productId, 'goulash');
    });

    test('каталог: плитка акций и фото-разделы', () async {
      final overview = await const CatalogApiLoader(api).load();

      expect(overview.categories.first.style, CategoryTileStyle.promo);
      expect(overview.categories.skip(1).every((t) => t.style == CategoryTileStyle.photo), isTrue);
    });

    test('раздел: подразделы товара становятся множеством', () async {
      final pork = await const CategoryApiLoader(api).load('pork');
      final shank = pork.products.firstWhere((p) => p.id == 'shank');

      expect(shank.subcategoryIds, {'bone-in'});
      expect(shank.unit, PriceUnit.kilogram);
    });

    test('карточка: упаковки, схема разделки, сроки хранения', () async {
      final shank = await const ProductApiLoader(api).load('shank');

      expect(shank.packages.map((p) => p.weightGrams), [2500, 15000]);
      expect(shank.cut?.caption, 'Голень или предплечье');
      expect(shank.storage.last.kind, StorageKind.shelfLife);
    });
  });

  group('ошибки API становятся ошибками фич с текстом для покупателя', () {
    const failing = FailingApi(ApiUnavailableException('timeout'));

    test('главная', () {
      expect(
        const HomeApiLoader(failing).load(),
        throwsA(isA<HomeLoadException>().having((e) => e.message, 'message', contains('Нет связи'))),
      );
    });

    test('каталог и раздел', () {
      expect(const CatalogApiLoader(failing).load(), throwsA(isA<CatalogLoadException>()));
      expect(const CategoryApiLoader(failing).load('pork'), throwsA(isA<CatalogLoadException>()));
    });

    test('карточка товара не раскрывает технических деталей', () {
      expect(
        const ProductApiLoader(FailingApi(ApiNotFoundException('product/x 404'))).load('x'),
        throwsA(isA<ProductLoadException>().having((e) => e.message, 'message', isNot(contains('404')))),
      );
    });
  });
}

final class FailingApi implements LoyaltyApi {
  const FailingApi(this.error);

  final ApiException error;

  @override
  Future<CatalogDto> fetchCatalog() async => throw error;

  @override
  Future<CategoryDto> fetchCategory(String categoryId) async => throw error;

  @override
  Future<HomeDto> fetchHome() async => throw error;

  @override
  Future<ProductDto> fetchProduct(String productId) async => throw error;
}
