/// Каталог: разделы магазина и товары раздела с подразделами, фильтрами
/// и сортировкой.
///
/// Фича не знает ни об API, ни о карточке товара: данные приходят через
/// [CatalogLoader] и [CategoryLoader], переходы уходят через [CatalogNavigate].
library;

export 'src/catalog_screen_factory.dart' show buildCatalogScreen, buildCategoryScreen;
export 'src/domain/catalog_destination.dart'
    show CatalogBack, CatalogDestination, ToCategory, ToNotifications, ToProduct, ToSearch, ToStorePicker;
export 'src/domain/catalog_models.dart'
    show CatalogOverview, CategoryListing, CategoryTile, CategoryTileStyle, PriceUnit, ProductCard, Subcategory;
export 'src/domain/catalog_ports.dart' show CatalogLoadException, CatalogLoader, CatalogNavigate, CategoryLoader;
