import 'package:meta/meta.dart';

enum PriceUnit { kilogram, pack }

/// Цена в копейках.
@immutable
final class Price {
  const Price({required this.amount, required this.unit, this.oldAmount, this.perKilogram});

  final int amount;
  final int? oldAmount;
  final PriceUnit unit;

  /// Цена за килограмм для штучного товара: «698 ₽ за 1 кг».
  final int? perKilogram;

  bool get isOnSale => oldAmount != null && oldAmount! > amount;

  int? get discountPercent => isOnSale ? ((oldAmount! - amount) * 100 / oldAmount!).round() : null;

  /// Цена килограмма, от которой считается стоимость упаковки.
  int? get kilogramAmount => unit == PriceUnit.kilogram ? amount : perKilogram;
}

@immutable
final class ProductPromotion {
  const ProductPromotion({required this.id, required this.title, required this.validUntil});

  final String id;
  final String title;
  final DateTime validUntil;

  /// «Акция действует до 25.12.2026».
  String get validityLabel {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'Акция действует до ${two(validUntil.day)}.${two(validUntil.month)}.${validUntil.year}';
  }
}

/// Вариант упаковки весового товара.
@immutable
final class PackageOption {
  const PackageOption({
    required this.id,
    required this.title,
    required this.details,
    required this.weightGrams,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String details;
  final int weightGrams;
  final String? imageUrl;

  /// Ориентировочная стоимость: точный вес и сумму считает касса.
  int approximateCost(int pricePerKilogram) => (pricePerKilogram * weightGrams / 1000).round();
}

@immutable
final class Availability {
  const Availability({required this.inStock, required this.storeAddress, required this.otherStoresCount});

  final bool inStock;
  final String storeAddress;
  final int otherStoresCount;
}

/// Схема разделки туши: откуда отруб.
@immutable
final class CutInfo {
  const CutInfo({required this.imageUrl, required this.title, required this.caption});

  final String imageUrl;
  final String title;
  final String caption;
}

/// Пищевая ценность на 100 г.
@immutable
final class Nutrition {
  const Nutrition({required this.proteins, required this.fats, required this.carbohydrates, required this.kcal});

  final double proteins;
  final double fats;
  final double carbohydrates;
  final int kcal;
}

enum StorageKind { temperature, afterOpening, shelfLife }

@immutable
final class StorageNote {
  const StorageNote({required this.kind, required this.text});

  final StorageKind kind;
  final String text;
}

@immutable
final class ProductDetails {
  const ProductDetails({
    required this.id,
    required this.title,
    required this.breadcrumbs,
    required this.subtitle,
    required this.imageUrls,
    required this.price,
    required this.packages,
    required this.availability,
    required this.description,
    required this.composition,
    required this.storage,
    this.promotion,
    this.cut,
    this.nutrition,
  });

  final String id;
  final String title;
  final List<String> breadcrumbs;
  final String subtitle;
  final List<String> imageUrls;
  final Price price;
  final ProductPromotion? promotion;
  final List<PackageOption> packages;
  final Availability availability;
  final String description;
  final String composition;
  final CutInfo? cut;
  final Nutrition? nutrition;
  final List<StorageNote> storage;
}
