import 'package:meta/meta.dart';

/// Куда пользователь хочет перейти из каталога.
@immutable
sealed class CatalogDestination {
  const CatalogDestination();
}

final class ToCategory extends CatalogDestination {
  const ToCategory({required this.categoryId, required this.title});

  final String categoryId;
  final String title;

  @override
  bool operator ==(Object other) => other is ToCategory && other.categoryId == categoryId && other.title == title;

  @override
  int get hashCode => Object.hash(categoryId, title);
}

final class ToProduct extends CatalogDestination {
  const ToProduct(this.productId);

  final String productId;

  @override
  bool operator ==(Object other) => other is ToProduct && other.productId == productId;

  @override
  int get hashCode => productId.hashCode;
}

final class ToSearch extends CatalogDestination {
  const ToSearch();
}

final class ToNotifications extends CatalogDestination {
  const ToNotifications();
}

final class ToStorePicker extends CatalogDestination {
  const ToStorePicker();
}

final class CatalogBack extends CatalogDestination {
  const CatalogBack();
}
