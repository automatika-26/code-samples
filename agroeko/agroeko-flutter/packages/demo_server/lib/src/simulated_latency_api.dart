import 'package:loyalty_api/loyalty_api.dart';

/// Декоратор: задержка перед каждым ответом, как у настоящей сети.
/// Нужен, чтобы в демо были видны состояния загрузки.
final class SimulatedLatencyApi implements LoyaltyApi {
  SimulatedLatencyApi(this._inner, {required this._latency});

  final LoyaltyApi _inner;
  final Duration _latency;

  Future<T> _delayed<T>(Future<T> Function() call) async {
    await Future<void>.delayed(_latency);
    return call();
  }

  @override
  Future<HomeDto> fetchHome() => _delayed(_inner.fetchHome);

  @override
  Future<CatalogDto> fetchCatalog() => _delayed(_inner.fetchCatalog);

  @override
  Future<CategoryDto> fetchCategory(String categoryId) => _delayed(() => _inner.fetchCategory(categoryId));

  @override
  Future<ProductDto> fetchProduct(String productId) => _delayed(() => _inner.fetchProduct(productId));
}
