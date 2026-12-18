import 'package:loyalty_api/loyalty_api.dart';
import 'package:product_feature/product_feature.dart';

import 'api_error_message.dart';

/// Порт карточки товара поверх API.
final class ProductApiLoader implements ProductLoader {
  const ProductApiLoader(this._api);

  final LoyaltyApi _api;

  @override
  Future<ProductDetails> load(String productId) async {
    try {
      return mapProduct(await _api.fetchProduct(productId));
    } on ApiException catch (error) {
      throw ProductLoadException(userMessage(error));
    }
  }
}

ProductDetails mapProduct(ProductDto dto) => ProductDetails(
  id: dto.id,
  title: dto.title,
  breadcrumbs: dto.breadcrumbs,
  subtitle: dto.subtitle,
  imageUrls: dto.imageUrls,
  price: Price(
    amount: dto.priceKopecks,
    oldAmount: dto.oldPriceKopecks,
    perKilogram: dto.pricePerKgKopecks,
    unit: switch (dto.unit) {
      PriceUnitDto.kilogram => PriceUnit.kilogram,
      PriceUnitDto.pack => PriceUnit.pack,
    },
  ),
  promotion: switch (dto.promotion) {
    final p? => ProductPromotion(id: p.id, title: p.title, validUntil: p.validUntil),
    null => null,
  },
  packages: [
    for (final p in dto.packages)
      PackageOption(id: p.id, title: p.title, details: p.details, weightGrams: p.weightGrams, imageUrl: p.imageUrl),
  ],
  availability: Availability(
    inStock: dto.availability.inStock,
    storeAddress: dto.availability.storeAddress,
    otherStoresCount: dto.availability.otherStoresCount,
  ),
  description: dto.description,
  composition: dto.composition,
  cut: switch (dto.cut) {
    final c? => CutInfo(imageUrl: c.imageUrl, title: c.title, caption: c.caption),
    null => null,
  },
  nutrition: switch (dto.nutrition) {
    final n? => Nutrition(proteins: n.proteins, fats: n.fats, carbohydrates: n.carbohydrates, kcal: n.kcal),
    null => null,
  },
  storage: [
    for (final note in dto.storage)
      StorageNote(
        text: note.text,
        kind: switch (note.kind) {
          StorageKindDto.temperature => StorageKind.temperature,
          StorageKindDto.afterOpening => StorageKind.afterOpening,
          StorageKindDto.shelfLife => StorageKind.shelfLife,
        },
      ),
  ],
);
