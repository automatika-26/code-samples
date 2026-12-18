import 'package:meta/meta.dart';

import 'json.dart';
import 'product_dto.dart';

@immutable
final class CatalogDto {
  const CatalogDto({required this.store, required this.unreadNotifications, required this.categories});

  factory CatalogDto.fromJson(Json json) => CatalogDto(
    store: StoreRefDto.fromJson(json.readObject('store')),
    unreadNotifications: json.read<int>('unreadNotifications'),
    categories: json.readList('categories', CategoryTileDto.fromJson),
  );

  final StoreRefDto store;
  final int unreadNotifications;
  final List<CategoryTileDto> categories;
}

@immutable
final class StoreRefDto {
  const StoreRefDto({required this.id, required this.address});

  factory StoreRefDto.fromJson(Json json) =>
      StoreRefDto(id: json.read<String>('id'), address: json.read<String>('address'));

  final String id;
  final String address;
}

enum CategoryKindDto { promo, regular }

@immutable
final class CategoryTileDto {
  const CategoryTileDto({required this.id, required this.title, required this.kind, this.imageUrl});

  factory CategoryTileDto.fromJson(Json json) => CategoryTileDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    kind: json.readEnum('kind', CategoryKindDto.values),
    imageUrl: json.readOptional<String>('imageUrl'),
  );

  final String id;
  final String title;
  final CategoryKindDto kind;
  final String? imageUrl;
}

@immutable
final class CategoryDto {
  const CategoryDto({required this.id, required this.title, required this.subcategories, required this.products});

  factory CategoryDto.fromJson(Json json) => CategoryDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    subcategories: json.readList('subcategories', SubcategoryDto.fromJson),
    products: json.readList('products', ProductSummaryDto.fromJson),
  );

  final String id;
  final String title;
  final List<SubcategoryDto> subcategories;
  final List<ProductSummaryDto> products;
}

@immutable
final class SubcategoryDto {
  const SubcategoryDto({required this.id, required this.title});

  factory SubcategoryDto.fromJson(Json json) =>
      SubcategoryDto(id: json.read<String>('id'), title: json.read<String>('title'));

  final String id;
  final String title;
}

@immutable
final class ProductSummaryDto {
  const ProductSummaryDto({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.priceKopecks,
    required this.unit,
    required this.inStock,
    required this.subcategoryIds,
    this.oldPriceKopecks,
    this.packLabel,
  });

  factory ProductSummaryDto.fromJson(Json json) => ProductSummaryDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    imageUrl: json.read<String>('imageUrl'),
    priceKopecks: json.read<int>('priceKopecks'),
    oldPriceKopecks: json.readOptional<int>('oldPriceKopecks'),
    unit: json.readEnum('unit', PriceUnitDto.values),
    packLabel: json.readOptional<String>('packLabel'),
    inStock: json.read<bool>('inStock'),
    subcategoryIds: json.readStrings('subcategoryIds'),
  );

  final String id;
  final String title;
  final String imageUrl;
  final int priceKopecks;
  final int? oldPriceKopecks;
  final PriceUnitDto unit;
  final String? packLabel;
  final bool inStock;
  final List<String> subcategoryIds;
}
