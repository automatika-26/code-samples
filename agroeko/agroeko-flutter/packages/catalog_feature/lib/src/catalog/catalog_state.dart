import 'package:meta/meta.dart';

import '../domain/catalog_destination.dart';
import '../domain/catalog_models.dart';

@immutable
sealed class CatalogState {
  const CatalogState();
}

final class CatalogInProgress extends CatalogState {
  const CatalogInProgress();
}

final class CatalogReady extends CatalogState {
  const CatalogReady(this.overview);
  final CatalogOverview overview;
}

final class CatalogFailed extends CatalogState {
  const CatalogFailed(this.message);
  final String message;
}

@immutable
sealed class CatalogEvent {
  const CatalogEvent();
}

final class CatalogAppeared extends CatalogEvent {
  const CatalogAppeared();
}

final class CatalogRetried extends CatalogEvent {
  const CatalogRetried();
}

final class CatalogLoaded extends CatalogEvent {
  const CatalogLoaded(this.overview);
  final CatalogOverview overview;
}

final class CatalogLoadFailed extends CatalogEvent {
  const CatalogLoadFailed(this.message);
  final String message;
}

final class CategoryTapped extends CatalogEvent {
  const CategoryTapped(this.tile);
  final CategoryTile tile;
}

final class CatalogSearchTapped extends CatalogEvent {
  const CatalogSearchTapped();
}

final class CatalogNotificationsTapped extends CatalogEvent {
  const CatalogNotificationsTapped();
}

final class CatalogStorePickerTapped extends CatalogEvent {
  const CatalogStorePickerTapped();
}

@immutable
sealed class CatalogEffect {
  const CatalogEffect();
}

final class LoadCatalog extends CatalogEffect {
  const LoadCatalog();

  @override
  bool operator ==(Object other) => other is LoadCatalog;

  @override
  int get hashCode => (LoadCatalog).hashCode;
}

final class CatalogNavigation extends CatalogEffect {
  const CatalogNavigation(this.destination);
  final CatalogDestination destination;

  @override
  bool operator ==(Object other) => other is CatalogNavigation && other.destination == destination;

  @override
  int get hashCode => destination.hashCode;
}
