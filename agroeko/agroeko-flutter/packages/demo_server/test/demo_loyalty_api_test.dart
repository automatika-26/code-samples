import 'package:demo_server/demo_server.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loyalty_api/loyalty_api.dart';

void main() {
  const sut = DemoLoyaltyApi();

  test('все фикстуры соответствуют контракту API', () async {
    final home = await sut.fetchHome();
    final catalog = await sut.fetchCatalog();

    expect(home.promotions, isNotEmpty);
    for (final tile in catalog.categories) {
      final category = await sut.fetchCategory(tile.id);
      for (final summary in category.products) {
        final product = await sut.fetchProduct(summary.id);
        expect(product.priceKopecks, summary.priceKopecks, reason: summary.id);
        expect(product.availability.inStock, summary.inStock, reason: summary.id);
      }
    }
  });

  test('товар из акции на главной существует', () async {
    final home = await sut.fetchHome();

    for (final promotion in home.promotions) {
      if (promotion.productId case final id?) {
        await expectLater(sut.fetchProduct(id), completes);
      }
    }
  });

  test('неизвестный товар — ApiNotFoundException', () {
    expect(sut.fetchProduct('missing'), throwsA(isA<ApiNotFoundException>()));
  });

  test('SimulatedLatencyApi отвечает после задержки', () {
    fakeAsync((async) {
      final api = SimulatedLatencyApi(sut, latency: const Duration(milliseconds: 300));
      CatalogDto? result;
      api.fetchCatalog().then((value) => result = value);

      async.elapse(const Duration(milliseconds: 299));
      expect(result, isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(result, isNotNull);
    });
  });
  test('адрес demo:// ведёт в ассеты пакета, https:// — в сеть', () {
    final local = resolveDemoImage('demo://product-golyashka.jpg');

    expect(local, isA<AssetImage>().having((i) => i.keyName, 'key', 'packages/demo_server/assets/images/product-golyashka.jpg'));
    expect(resolveDemoImage('https://example.com/a.jpg'), isA<NetworkImage>());
  });
}
