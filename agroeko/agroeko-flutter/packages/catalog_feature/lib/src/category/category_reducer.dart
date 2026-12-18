import 'package:udf/udf.dart';

import '../domain/catalog_destination.dart';
import '../domain/product_filter.dart';
import 'category_state.dart';

final class CategoryReducer implements Reducer<CategoryState, CategoryEvent, CategoryEffect> {
  const CategoryReducer();

  @override
  (CategoryState, CategoryEffect?) reduce(CategoryState state, CategoryEvent event) => switch (event) {
    CategoryAppeared() || CategoryRetried() => (
      CategoryInProgress(state.header),
      LoadCategory(state.header.id),
    ),
    CategoryLoaded(:final listing) => (CategoryReady(state.header, listing: listing), null),
    CategoryLoadFailed(:final message) => (CategoryFailed(state.header, message), null),
    SubcategorySelected(:final subcategoryId) => _refine(state, (f) => f.copyWith(subcategoryId: () => subcategoryId)),
    SortToggled() => _refine(state, (f) => f.copyWith(sort: f.sort.toggled)),
    InStockToggled() => _refine(state, (f) => f.copyWith(onlyInStock: !f.onlyInStock)),
    OnSaleToggled() => _refine(state, (f) => f.copyWith(onlyOnSale: !f.onlyOnSale)),
    FiltersReset() => _refine(state, (f) => ProductFilter(sort: f.sort)),
    ProductTapped(:final productId) => (state, CategoryNavigation(ToProduct(productId))),
    CategoryBackTapped() => (state, const CategoryNavigation(CatalogBack())),
    CategorySearchTapped() => (state, const CategoryNavigation(ToSearch())),
  };

  /// Фильтры меняются только у загруженного списка.
  (CategoryState, CategoryEffect?) _refine(CategoryState state, ProductFilter Function(ProductFilter) change) =>
      switch (state) {
        CategoryReady(:final filter) => (state.withFilter(change(filter)), null),
        _ => (state, null),
      };
}
