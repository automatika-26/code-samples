import 'package:udf/udf.dart';

import '../domain/product_ports.dart';
import 'product_state.dart';

final class ProductEffectHandler implements EffectHandler<ProductEffect, ProductEvent> {
  ProductEffectHandler({required this._loader, required this._navigate});

  final ProductLoader _loader;
  final ProductNavigate _navigate;
  final _latest = LatestOnly();

  @override
  Future<void> handle(ProductEffect effect, Dispatch<ProductEvent> dispatch) async {
    switch (effect) {
      case LoadProduct(:final productId):
        await _latest.run<ProductEvent>(() async {
          try {
            return ProductLoaded(await _loader.load(productId));
          } on ProductLoadException catch (error) {
            return ProductLoadFailed(error.message);
          }
        }, dispatch);
      case ProductNavigation(:final destination):
        _navigate(destination);
    }
  }
}
