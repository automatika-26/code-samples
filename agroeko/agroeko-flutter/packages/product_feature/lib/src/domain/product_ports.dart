import 'product_destination.dart';
import 'product_models.dart';

/// Карточка товара по id. Бросает [ProductLoadException].
abstract interface class ProductLoader {
  Future<ProductDetails> load(String productId);
}

final class ProductLoadException implements Exception {
  const ProductLoadException(this.message);

  final String message;
}

typedef ProductNavigate = void Function(ProductDestination destination);
