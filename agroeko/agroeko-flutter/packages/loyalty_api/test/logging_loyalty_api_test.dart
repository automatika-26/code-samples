import 'package:loyalty_api/loyalty_api.dart';
import 'package:test/test.dart';

void main() {
  group('LoggingLoyaltyApi', () {
    test('передаёт запрос дальше и пишет успешный результат', () async {
      final sut = makeSut();

      final catalog = await sut.api.fetchCatalog();

      expect(catalog, same(sut.inner.catalog));
      expect(sut.lines, ['api catalog: ok, 0 мс']);
    });

    test('пишет ошибку API и пробрасывает её без изменений', () async {
      final sut = makeSut(error: const ApiNotFoundException('нет товара'));

      await expectLater(sut.api.fetchProduct('x'), throwsA(isA<ApiNotFoundException>()));
      expect(sut.lines, ['api product/x: ApiNotFoundException — нет товара']);
    });
  });
}

({LoggingLoyaltyApi api, StubApi inner, List<String> lines}) makeSut({ApiException? error}) {
  final inner = StubApi(error);
  final lines = <String>[];
  final api = LoggingLoyaltyApi(inner, log: lines.add, stopwatch: FrozenStopwatch.new);
  return (api: api, inner: inner, lines: lines);
}

final class FrozenStopwatch implements Stopwatch {
  @override
  int get elapsedMilliseconds => 0;

  @override
  void start() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class StubApi implements LoyaltyApi {
  StubApi(this._error);

  final ApiException? _error;
  final catalog = const CatalogDto(
    store: StoreRefDto(id: 's1', address: 'ул. Плехановская, 22'),
    unreadNotifications: 0,
    categories: [],
  );

  Future<T> _reply<T>(T value) async => _error == null ? value : throw _error;

  @override
  Future<CatalogDto> fetchCatalog() => _reply(catalog);

  @override
  Future<CategoryDto> fetchCategory(String categoryId) => throw UnimplementedError();

  @override
  Future<HomeDto> fetchHome() => throw UnimplementedError();

  @override
  Future<ProductDto> fetchProduct(String productId) async => throw _error ?? UnimplementedError();
}
