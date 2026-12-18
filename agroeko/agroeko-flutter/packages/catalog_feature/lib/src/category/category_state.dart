import 'package:meta/meta.dart';

import '../domain/catalog_destination.dart';
import '../domain/catalog_models.dart';
import '../domain/product_filter.dart';

/// Что известно о разделе ещё до загрузки: заголовок не мигает.
@immutable
final class CategoryHeader {
  const CategoryHeader({required this.id, required this.title});

  final String id;
  final String title;
}

@immutable
sealed class CategoryState {
  const CategoryState(this.header);
  final CategoryHeader header;
}

final class CategoryInProgress extends CategoryState {
  const CategoryInProgress(super.header);
}

final class CategoryReady extends CategoryState {
  CategoryReady(super.header, {required this.listing, this.filter = const ProductFilter()})
    : visibleProducts = filter.apply(listing.products);

  final CategoryListing listing;
  final ProductFilter filter;

  /// Товары после отбора и сортировки — считаются один раз на состояние.
  final List<ProductCard> visibleProducts;

  CategoryReady withFilter(ProductFilter filter) => CategoryReady(header, listing: listing, filter: filter);
}

final class CategoryFailed extends CategoryState {
  const CategoryFailed(super.header, this.message);
  final String message;
}

@immutable
sealed class CategoryEvent {
  const CategoryEvent();
}

final class CategoryAppeared extends CategoryEvent {
  const CategoryAppeared();
}

final class CategoryRetried extends CategoryEvent {
  const CategoryRetried();
}

final class CategoryLoaded extends CategoryEvent {
  const CategoryLoaded(this.listing);
  final CategoryListing listing;
}

final class CategoryLoadFailed extends CategoryEvent {
  const CategoryLoadFailed(this.message);
  final String message;
}

/// `null` — «Все».
final class SubcategorySelected extends CategoryEvent {
  const SubcategorySelected(this.subcategoryId);
  final String? subcategoryId;
}

final class SortToggled extends CategoryEvent {
  const SortToggled();
}

final class InStockToggled extends CategoryEvent {
  const InStockToggled();
}

final class OnSaleToggled extends CategoryEvent {
  const OnSaleToggled();
}

final class FiltersReset extends CategoryEvent {
  const FiltersReset();
}

final class ProductTapped extends CategoryEvent {
  const ProductTapped(this.productId);
  final String productId;
}

final class CategoryBackTapped extends CategoryEvent {
  const CategoryBackTapped();
}

final class CategorySearchTapped extends CategoryEvent {
  const CategorySearchTapped();
}

@immutable
sealed class CategoryEffect {
  const CategoryEffect();
}

final class LoadCategory extends CategoryEffect {
  const LoadCategory(this.categoryId);
  final String categoryId;

  @override
  bool operator ==(Object other) => other is LoadCategory && other.categoryId == categoryId;

  @override
  int get hashCode => categoryId.hashCode;
}

final class CategoryNavigation extends CategoryEffect {
  const CategoryNavigation(this.destination);
  final CatalogDestination destination;

  @override
  bool operator ==(Object other) => other is CategoryNavigation && other.destination == destination;

  @override
  int get hashCode => destination.hashCode;
}
