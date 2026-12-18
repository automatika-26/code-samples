import 'package:udf/udf.dart';

import '../domain/catalog_ports.dart';
import 'catalog_state.dart';

final class CatalogEffectHandler implements EffectHandler<CatalogEffect, CatalogEvent> {
  CatalogEffectHandler({required this._loader, required this._navigate});

  final CatalogLoader _loader;
  final CatalogNavigate _navigate;
  final _latest = LatestOnly();

  @override
  Future<void> handle(CatalogEffect effect, Dispatch<CatalogEvent> dispatch) async {
    switch (effect) {
      case LoadCatalog():
        await _latest.run<CatalogEvent>(() async {
          try {
            return CatalogLoaded(await _loader.load());
          } on CatalogLoadException catch (error) {
            return CatalogLoadFailed(error.message);
          }
        }, dispatch);
      case CatalogNavigation(:final destination):
        _navigate(destination);
    }
  }
}
