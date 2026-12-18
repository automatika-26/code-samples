import 'api_exception.dart';
import 'dto/catalog_dto.dart';
import 'dto/home_dto.dart';
import 'dto/product_dto.dart';
import 'loyalty_api.dart';

/// Декоратор: пишет в журнал каждый запрос, его длительность и ошибку.
///
/// Логирование добавляется в composition root обёрткой — ни реализация API,
/// ни фичи об этом не знают.
final class LoggingLoyaltyApi implements LoyaltyApi {
  LoggingLoyaltyApi(this._inner, {required this._log, Stopwatch Function()? stopwatch})
    : _stopwatch = stopwatch ?? Stopwatch.new;

  final LoyaltyApi _inner;
  final void Function(String line) _log;
  final Stopwatch Function() _stopwatch;

  @override
  Future<HomeDto> fetchHome() => _logged('home', _inner.fetchHome);

  @override
  Future<CatalogDto> fetchCatalog() => _logged('catalog', _inner.fetchCatalog);

  @override
  Future<CategoryDto> fetchCategory(String categoryId) =>
      _logged('category/$categoryId', () => _inner.fetchCategory(categoryId));

  @override
  Future<ProductDto> fetchProduct(String productId) =>
      _logged('product/$productId', () => _inner.fetchProduct(productId));

  Future<T> _logged<T>(String request, Future<T> Function() call) async {
    final watch = _stopwatch()..start();
    try {
      final result = await call();
      _log('api $request: ok, ${watch.elapsedMilliseconds} мс');
      return result;
    } on ApiException catch (error) {
      _log('api $request: ${error.runtimeType} — ${error.message}');
      rethrow;
    }
  }
}
