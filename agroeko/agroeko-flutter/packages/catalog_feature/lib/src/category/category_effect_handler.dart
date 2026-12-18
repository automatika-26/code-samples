import 'package:udf/udf.dart';

import '../domain/catalog_ports.dart';
import 'category_state.dart';

final class CategoryEffectHandler implements EffectHandler<CategoryEffect, CategoryEvent> {
  CategoryEffectHandler({required this._loader, required this._navigate});

  final CategoryLoader _loader;
  final CatalogNavigate _navigate;
  final _latest = LatestOnly();

  @override
  Future<void> handle(CategoryEffect effect, Dispatch<CategoryEvent> dispatch) async {
    switch (effect) {
      case LoadCategory(:final categoryId):
        await _latest.run<CategoryEvent>(() async {
          try {
            return CategoryLoaded(await _loader.load(categoryId));
          } on CatalogLoadException catch (error) {
            return CategoryLoadFailed(error.message);
          }
        }, dispatch);
      case CategoryNavigation(:final destination):
        _navigate(destination);
    }
  }
}
