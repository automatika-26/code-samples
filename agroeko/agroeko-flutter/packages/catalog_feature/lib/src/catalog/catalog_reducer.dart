import 'package:udf/udf.dart';

import '../domain/catalog_destination.dart';
import 'catalog_state.dart';

final class CatalogReducer implements Reducer<CatalogState, CatalogEvent, CatalogEffect> {
  const CatalogReducer();

  @override
  (CatalogState, CatalogEffect?) reduce(CatalogState state, CatalogEvent event) => switch (event) {
    CatalogAppeared() || CatalogRetried() => (const CatalogInProgress(), const LoadCatalog()),
    CatalogLoaded(:final overview) => (CatalogReady(overview), null),
    CatalogLoadFailed(:final message) => (CatalogFailed(message), null),
    CategoryTapped(:final tile) => (
      state,
      CatalogNavigation(ToCategory(categoryId: tile.id, title: tile.title)),
    ),
    CatalogSearchTapped() => (state, const CatalogNavigation(ToSearch())),
    CatalogNotificationsTapped() => (state, const CatalogNavigation(ToNotifications())),
    CatalogStorePickerTapped() => (state, const CatalogNavigation(ToStorePicker())),
  };
}
