/// Карточка товара: фото, цена и акция, упаковки с расчётом стоимости,
/// наличие в магазине, описание, схема разделки, пищевая ценность, хранение.
///
/// Данные приходят через [ProductLoader], переходы — через [ProductNavigate].
library;

export 'src/domain/product_destination.dart' show ProductBack, ProductDestination, ToPromotion, ToStoresAvailability;
export 'src/domain/product_models.dart'
    show Availability, CutInfo, Nutrition, PackageOption, Price, PriceUnit, ProductDetails, ProductPromotion, StorageKind, StorageNote;
export 'src/domain/product_ports.dart' show ProductLoadException, ProductLoader, ProductNavigate;
export 'src/product_screen_factory.dart' show buildProductScreen;
