import 'package:meta/meta.dart';

/// Куда пользователь хочет перейти с главной.
@immutable
sealed class HomeDestination {
  const HomeDestination();
}

final class ToProduct extends HomeDestination {
  const ToProduct(this.productId);
  final String productId;

  @override
  bool operator ==(Object other) => other is ToProduct && other.productId == productId;

  @override
  int get hashCode => productId.hashCode;
}

final class ToPromotion extends HomeDestination {
  const ToPromotion(this.promotionId);
  final String promotionId;

  @override
  bool operator ==(Object other) => other is ToPromotion && other.promotionId == promotionId;

  @override
  int get hashCode => promotionId.hashCode;
}

final class ToStore extends HomeDestination {
  const ToStore(this.storeId);
  final String storeId;

  @override
  bool operator ==(Object other) => other is ToStore && other.storeId == storeId;

  @override
  int get hashCode => storeId.hashCode;
}

final class ToAllPromotions extends HomeDestination {
  const ToAllPromotions();
}

final class ToAllStores extends HomeDestination {
  const ToAllStores();
}

final class ToStorePicker extends HomeDestination {
  const ToStorePicker();
}

final class ToNotifications extends HomeDestination {
  const ToNotifications();
}

final class ToFeedback extends HomeDestination {
  const ToFeedback();
}

final class ToPrivacyPolicy extends HomeDestination {
  const ToPrivacyPolicy();
}
