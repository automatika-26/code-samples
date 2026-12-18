import 'package:meta/meta.dart';

import 'json.dart';

/// За что указана цена: за килограмм (весовой товар) или за упаковку.
enum PriceUnitDto { kilogram, pack }

enum StorageKindDto { temperature, afterOpening, shelfLife }

@immutable
final class ProductDto {
  const ProductDto({
    required this.id,
    required this.title,
    required this.breadcrumbs,
    required this.subtitle,
    required this.imageUrls,
    required this.priceKopecks,
    required this.unit,
    required this.availability,
    required this.description,
    required this.composition,
    required this.packages,
    required this.storage,
    this.oldPriceKopecks,
    this.pricePerKgKopecks,
    this.promotion,
    this.cut,
    this.nutrition,
  });

  factory ProductDto.fromJson(Json json) => ProductDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    breadcrumbs: json.readStrings('breadcrumbs'),
    subtitle: json.read<String>('subtitle'),
    imageUrls: json.readStrings('imageUrls'),
    priceKopecks: json.read<int>('priceKopecks'),
    oldPriceKopecks: json.readOptional<int>('oldPriceKopecks'),
    unit: json.readEnum('unit', PriceUnitDto.values),
    pricePerKgKopecks: json.readOptional<int>('pricePerKgKopecks'),
    promotion: switch (json.readOptionalObject('promotion')) {
      final promotion? => ProductPromotionDto.fromJson(promotion),
      null => null,
    },
    packages: json.readList('packages', PackageDto.fromJson),
    availability: AvailabilityDto.fromJson(json.readObject('availability')),
    description: json.read<String>('description'),
    composition: json.read<String>('composition'),
    cut: switch (json.readOptionalObject('cut')) {
      final cut? => CutDto.fromJson(cut),
      null => null,
    },
    nutrition: switch (json.readOptionalObject('nutrition')) {
      final nutrition? => NutritionDto.fromJson(nutrition),
      null => null,
    },
    storage: json.readList('storage', StorageNoteDto.fromJson),
  );

  final String id;
  final String title;
  final List<String> breadcrumbs;
  final String subtitle;
  final List<String> imageUrls;
  final int priceKopecks;
  final int? oldPriceKopecks;
  final PriceUnitDto unit;
  final int? pricePerKgKopecks;
  final ProductPromotionDto? promotion;
  final List<PackageDto> packages;
  final AvailabilityDto availability;
  final String description;
  final String composition;
  final CutDto? cut;
  final NutritionDto? nutrition;
  final List<StorageNoteDto> storage;
}

@immutable
final class ProductPromotionDto {
  const ProductPromotionDto({required this.id, required this.title, required this.validUntil});

  factory ProductPromotionDto.fromJson(Json json) => ProductPromotionDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    validUntil: json.readDate('validUntil'),
  );

  final String id;
  final String title;
  final DateTime validUntil;
}

@immutable
final class PackageDto {
  const PackageDto({required this.id, required this.title, required this.details, required this.weightGrams, this.imageUrl});

  factory PackageDto.fromJson(Json json) => PackageDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    details: json.read<String>('details'),
    weightGrams: json.read<int>('weightGrams'),
    imageUrl: json.readOptional<String>('imageUrl'),
  );

  final String id;
  final String title;
  final String details;
  final int weightGrams;
  final String? imageUrl;
}

@immutable
final class AvailabilityDto {
  const AvailabilityDto({required this.inStock, required this.storeAddress, required this.otherStoresCount});

  factory AvailabilityDto.fromJson(Json json) => AvailabilityDto(
    inStock: json.read<bool>('inStock'),
    storeAddress: json.read<String>('storeAddress'),
    otherStoresCount: json.read<int>('otherStoresCount'),
  );

  final bool inStock;
  final String storeAddress;
  final int otherStoresCount;
}

@immutable
final class CutDto {
  const CutDto({required this.imageUrl, required this.title, required this.caption});

  factory CutDto.fromJson(Json json) => CutDto(
    imageUrl: json.read<String>('imageUrl'),
    title: json.read<String>('title'),
    caption: json.read<String>('caption'),
  );

  final String imageUrl;
  final String title;
  final String caption;
}

@immutable
final class NutritionDto {
  const NutritionDto({required this.proteins, required this.fats, required this.carbohydrates, required this.kcal});

  factory NutritionDto.fromJson(Json json) => NutritionDto(
    proteins: json.read<num>('proteins').toDouble(),
    fats: json.read<num>('fats').toDouble(),
    carbohydrates: json.read<num>('carbohydrates').toDouble(),
    kcal: json.read<int>('kcal'),
  );

  final double proteins;
  final double fats;
  final double carbohydrates;
  final int kcal;
}

@immutable
final class StorageNoteDto {
  const StorageNoteDto({required this.kind, required this.text});

  factory StorageNoteDto.fromJson(Json json) =>
      StorageNoteDto(kind: json.readEnum('kind', StorageKindDto.values), text: json.read<String>('text'));

  final StorageKindDto kind;
  final String text;
}
