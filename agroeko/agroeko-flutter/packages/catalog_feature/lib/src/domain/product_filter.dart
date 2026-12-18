import 'package:meta/meta.dart';

import 'catalog_models.dart';

enum SortOrder {
  cheapFirst('Сначала дешевле'),
  expensiveFirst('Сначала дороже');

  const SortOrder(this.label);
  final String label;

  SortOrder get toggled => this == cheapFirst ? expensiveFirst : cheapFirst;
}

/// Выбор покупателя в списке товаров раздела.
@immutable
final class ProductFilter {
  const ProductFilter({
    this.subcategoryId,
    this.sort = SortOrder.cheapFirst,
    this.onlyInStock = false,
    this.onlyOnSale = false,
  });

  /// `null` — «Все».
  final String? subcategoryId;
  final SortOrder sort;
  final bool onlyInStock;
  final bool onlyOnSale;

  bool get isDefault => subcategoryId == null && !onlyInStock && !onlyOnSale;

  ProductFilter copyWith({String? Function()? subcategoryId, SortOrder? sort, bool? onlyInStock, bool? onlyOnSale}) =>
      ProductFilter(
        subcategoryId: subcategoryId == null ? this.subcategoryId : subcategoryId(),
        sort: sort ?? this.sort,
        onlyInStock: onlyInStock ?? this.onlyInStock,
        onlyOnSale: onlyOnSale ?? this.onlyOnSale,
      );

  /// Отбор и порядок: сначала товары в наличии, внутри — по цене.
  /// При равной цене сохраняется порядок сервера.
  List<ProductCard> apply(List<ProductCard> products) {
    final selected = [
      for (final (index, product) in products.indexed)
        if (_matches(product)) (index, product),
    ];
    selected.sort((a, b) {
      final (indexA, productA) = a;
      final (indexB, productB) = b;
      if (productA.inStock != productB.inStock) return productA.inStock ? -1 : 1;
      final byPrice = productA.price.compareTo(productB.price);
      if (byPrice != 0) return sort == SortOrder.cheapFirst ? byPrice : -byPrice;
      return indexA.compareTo(indexB);
    });
    return [for (final (_, product) in selected) product];
  }

  bool _matches(ProductCard product) =>
      (subcategoryId == null || product.subcategoryIds.contains(subcategoryId)) &&
      (!onlyInStock || product.inStock) &&
      (!onlyOnSale || product.isOnSale);

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.subcategoryId == subcategoryId &&
      other.sort == sort &&
      other.onlyInStock == onlyInStock &&
      other.onlyOnSale == onlyOnSale;

  @override
  int get hashCode => Object.hash(subcategoryId, sort, onlyInStock, onlyOnSale);
}
