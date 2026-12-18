import 'package:meta/meta.dart';

import '../domain/product_destination.dart';
import '../domain/product_models.dart';

@immutable
sealed class ProductState {
  const ProductState(this.productId);
  final String productId;
}

final class ProductInProgress extends ProductState {
  const ProductInProgress(super.productId);
}

final class ProductReady extends ProductState {
  ProductReady(this.details, {this.photoIndex = 0, String? selectedPackageId})
    : selectedPackageId = selectedPackageId ?? details.packages.firstOrNull?.id,
      super(details.id);

  final ProductDetails details;
  final int photoIndex;
  final String? selectedPackageId;

  ProductReady copyWith({int? photoIndex, String? selectedPackageId}) => ProductReady(
    details,
    photoIndex: photoIndex ?? this.photoIndex,
    selectedPackageId: selectedPackageId ?? this.selectedPackageId,
  );
}

final class ProductFailed extends ProductState {
  const ProductFailed(super.productId, this.message);
  final String message;
}

@immutable
sealed class ProductEvent {
  const ProductEvent();
}

final class ProductAppeared extends ProductEvent {
  const ProductAppeared();
}

final class ProductRetried extends ProductEvent {
  const ProductRetried();
}

final class ProductLoaded extends ProductEvent {
  const ProductLoaded(this.details);
  final ProductDetails details;
}

final class ProductLoadFailed extends ProductEvent {
  const ProductLoadFailed(this.message);
  final String message;
}

final class PhotoChanged extends ProductEvent {
  const PhotoChanged(this.index);
  final int index;
}

final class PackageSelected extends ProductEvent {
  const PackageSelected(this.packageId);
  final String packageId;
}

final class PromotionTapped extends ProductEvent {
  const PromotionTapped();
}

final class OtherStoresTapped extends ProductEvent {
  const OtherStoresTapped();
}

final class BackTapped extends ProductEvent {
  const BackTapped();
}

@immutable
sealed class ProductEffect {
  const ProductEffect();
}

final class LoadProduct extends ProductEffect {
  const LoadProduct(this.productId);
  final String productId;

  @override
  bool operator ==(Object other) => other is LoadProduct && other.productId == productId;

  @override
  int get hashCode => productId.hashCode;
}

final class ProductNavigation extends ProductEffect {
  const ProductNavigation(this.destination);
  final ProductDestination destination;

  @override
  bool operator ==(Object other) => other is ProductNavigation && other.destination == destination;

  @override
  int get hashCode => destination.hashCode;
}
