/// Контракт API приложения лояльности: интерфейс, DTO и декораторы.
///
/// Чистый Dart без Flutter. Фичи об этом пакете не знают — DTO
/// переводятся в их модели адаптерами в composition root приложения.
library;

export 'src/api_exception.dart' show ApiException, ApiFormatException, ApiNotFoundException, ApiUnavailableException;
export 'src/dto/catalog_dto.dart' show CatalogDto, CategoryDto, CategoryKindDto, CategoryTileDto, ProductSummaryDto, StoreRefDto, SubcategoryDto;
export 'src/dto/home_dto.dart' show HomeDto, LoyaltyAccountDto, PromotionDto, StoreDto;
export 'src/dto/product_dto.dart' show AvailabilityDto, CutDto, NutritionDto, PackageDto, PriceUnitDto, ProductDto, ProductPromotionDto, StorageKindDto, StorageNoteDto;
export 'src/logging_loyalty_api.dart' show LoggingLoyaltyApi;
export 'src/loyalty_api.dart' show LoyaltyApi;
