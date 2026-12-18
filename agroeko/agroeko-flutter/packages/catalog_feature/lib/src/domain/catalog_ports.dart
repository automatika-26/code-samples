import 'catalog_destination.dart';
import 'catalog_models.dart';

/// Разделы каталога для выбранного магазина. Бросает [CatalogLoadException].
abstract interface class CatalogLoader {
  Future<CatalogOverview> load();
}

/// Товары раздела. Бросает [CatalogLoadException].
abstract interface class CategoryLoader {
  Future<CategoryListing> load(String categoryId);
}

final class CatalogLoadException implements Exception {
  const CatalogLoadException(this.message);

  final String message;
}

typedef CatalogNavigate = void Function(CatalogDestination destination);
