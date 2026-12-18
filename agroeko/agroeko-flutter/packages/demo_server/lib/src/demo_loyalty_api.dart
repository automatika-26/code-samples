import 'package:loyalty_api/loyalty_api.dart';

import 'fixtures.dart' as fixtures;

/// Отвечает JSON-фикстурами, разобранными теми же DTO, что и ответы
/// настоящего сервера: ошибки контракта проявятся уже в демо.
final class DemoLoyaltyApi implements LoyaltyApi {
  const DemoLoyaltyApi();

  @override
  Future<HomeDto> fetchHome() async => HomeDto.fromJson(fixtures.home());

  @override
  Future<CatalogDto> fetchCatalog() async => CatalogDto.fromJson(fixtures.catalog());

  @override
  Future<CategoryDto> fetchCategory(String categoryId) async => CategoryDto.fromJson(
    fixtures.category(categoryId) ?? (throw ApiNotFoundException('Раздел $categoryId не найден')),
  );

  @override
  Future<ProductDto> fetchProduct(String productId) async => ProductDto.fromJson(
    fixtures.product(productId) ?? (throw ApiNotFoundException('Товар $productId не найден')),
  );
}
