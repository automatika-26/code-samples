import 'package:meta/meta.dart';

@immutable
sealed class ProductDestination {
  const ProductDestination();
}

final class ProductBack extends ProductDestination {
  const ProductBack();
}

final class ToPromotion extends ProductDestination {
  const ToPromotion(this.promotionId);
  final String promotionId;

  @override
  bool operator ==(Object other) => other is ToPromotion && other.promotionId == promotionId;

  @override
  int get hashCode => promotionId.hashCode;
}

/// Наличие товара в других магазинах сети.
final class ToStoresAvailability extends ProductDestination {
  const ToStoresAvailability(this.productId);
  final String productId;

  @override
  bool operator ==(Object other) => other is ToStoresAvailability && other.productId == productId;

  @override
  int get hashCode => productId.hashCode;
}
