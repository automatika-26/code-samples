import 'dto/catalog_dto.dart';
import 'dto/home_dto.dart';
import 'dto/product_dto.dart';

/// Серверный API приложения.
///
/// Каждый метод бросает только [ApiException] и его подтипы — транспортные
/// ошибки реализации переводят сами.
abstract interface class LoyaltyApi {
  /// Главная: бонусный счёт, акции, ближайшие магазины.
  Future<HomeDto> fetchHome();

  /// Разделы каталога для выбранного магазина.
  Future<CatalogDto> fetchCatalog();

  /// Подразделы и товары раздела.
  Future<CategoryDto> fetchCategory(String categoryId);

  /// Карточка товара.
  Future<ProductDto> fetchProduct(String productId);
}
