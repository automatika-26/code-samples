import 'package:meta/meta.dart';

@immutable
final class CatalogOverview {
  const CatalogOverview({required this.storeAddress, required this.unreadNotifications, required this.categories});

  final String storeAddress;
  final int unreadNotifications;
  final List<CategoryTile> categories;
}

/// Плитка акций — лаймовая с иконкой, обычный раздел — фото с подписью.
enum CategoryTileStyle { promo, photo }

@immutable
final class CategoryTile {
  const CategoryTile({required this.id, required this.title, required this.style, this.imageUrl});

  final String id;
  final String title;
  final CategoryTileStyle style;
  final String? imageUrl;
}

@immutable
final class CategoryListing {
  const CategoryListing({required this.id, required this.title, required this.subcategories, required this.products});

  final String id;
  final String title;
  final List<Subcategory> subcategories;
  final List<ProductCard> products;
}

@immutable
final class Subcategory {
  const Subcategory({required this.id, required this.title});

  final String id;
  final String title;
}

enum PriceUnit { kilogram, pack }

/// Товар в списке раздела. Цены — в копейках.
@immutable
final class ProductCard {
  const ProductCard({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.unit,
    required this.inStock,
    required this.subcategoryIds,
    this.oldPrice,
    this.packLabel,
  });

  final String id;
  final String title;
  final String imageUrl;
  final int price;
  final int? oldPrice;
  final PriceUnit unit;
  final String? packLabel;
  final bool inStock;
  final Set<String> subcategoryIds;

  bool get isOnSale => oldPrice != null && oldPrice! > price;

  /// Скидка в процентах, округлённая до целого: 459 → 389 ₽ даёт 15.
  int? get discountPercent => isOnSale ? ((oldPrice! - price) * 100 / oldPrice!).round() : null;

  String get unitLabel => switch (unit) {
    PriceUnit.kilogram => 'за 1 кг',
    PriceUnit.pack => packLabel ?? 'за упаковку',
  };
}
