import 'package:catalog_feature/catalog_feature.dart';
import 'package:loyalty_api/loyalty_api.dart';

import 'api_error_message.dart';

/// Порт разделов каталога поверх API.
final class CatalogApiLoader implements CatalogLoader {
  const CatalogApiLoader(this._api);

  final LoyaltyApi _api;

  @override
  Future<CatalogOverview> load() async {
    try {
      return mapCatalog(await _api.fetchCatalog());
    } on ApiException catch (error) {
      throw CatalogLoadException(userMessage(error));
    }
  }
}

/// Порт товаров раздела поверх API.
final class CategoryApiLoader implements CategoryLoader {
  const CategoryApiLoader(this._api);

  final LoyaltyApi _api;

  @override
  Future<CategoryListing> load(String categoryId) async {
    try {
      return mapCategory(await _api.fetchCategory(categoryId));
    } on ApiException catch (error) {
      throw CatalogLoadException(userMessage(error));
    }
  }
}

CatalogOverview mapCatalog(CatalogDto dto) => CatalogOverview(
  storeAddress: dto.store.address,
  unreadNotifications: dto.unreadNotifications,
  categories: [
    for (final tile in dto.categories)
      CategoryTile(
        id: tile.id,
        title: tile.title,
        imageUrl: tile.imageUrl,
        style: switch (tile.kind) {
          CategoryKindDto.promo => CategoryTileStyle.promo,
          CategoryKindDto.regular => CategoryTileStyle.photo,
        },
      ),
  ],
);

CategoryListing mapCategory(CategoryDto dto) => CategoryListing(
  id: dto.id,
  title: dto.title,
  subcategories: [for (final s in dto.subcategories) Subcategory(id: s.id, title: s.title)],
  products: [
    for (final p in dto.products)
      ProductCard(
        id: p.id,
        title: p.title,
        imageUrl: p.imageUrl,
        price: p.priceKopecks,
        oldPrice: p.oldPriceKopecks,
        unit: switch (p.unit) {
          PriceUnitDto.kilogram => PriceUnit.kilogram,
          PriceUnitDto.pack => PriceUnit.pack,
        },
        packLabel: p.packLabel,
        inStock: p.inStock,
        subcategoryIds: p.subcategoryIds.toSet(),
      ),
  ],
);
