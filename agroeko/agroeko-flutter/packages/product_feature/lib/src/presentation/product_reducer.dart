import 'package:udf/udf.dart';

import '../domain/product_destination.dart';
import '../domain/product_models.dart';
import 'product_state.dart';

final class ProductReducer implements Reducer<ProductState, ProductEvent, ProductEffect> {
  const ProductReducer();

  @override
  (ProductState, ProductEffect?) reduce(ProductState state, ProductEvent event) => switch (event) {
    ProductAppeared() || ProductRetried() => (
      ProductInProgress(state.productId),
      LoadProduct(state.productId),
    ),
    ProductLoaded(:final details) => (ProductReady(details), null),
    ProductLoadFailed(:final message) => (ProductFailed(state.productId, message), null),
    PhotoChanged(:final index) => switch (state) {
      ProductReady() => (state.copyWith(photoIndex: index), null),
      _ => (state, null),
    },
    PackageSelected(:final packageId) => switch (state) {
      ProductReady(:final details) when details.packages.any((p) => p.id == packageId) => (
        state.copyWith(selectedPackageId: packageId),
        null,
      ),
      _ => (state, null),
    },
    PromotionTapped() => switch (state) {
      ProductReady(details: ProductDetails(promotion: final promotion?)) => (
        state,
        ProductNavigation(ToPromotion(promotion.id)),
      ),
      _ => (state, null),
    },
    OtherStoresTapped() => (state, ProductNavigation(ToStoresAvailability(state.productId))),
    BackTapped() => (state, const ProductNavigation(ProductBack())),
  };
}
