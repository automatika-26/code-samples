/// Главная: бонусная карта с QR-кодом, акции, магазины рядом, отзыв.
///
/// Фича владеет своими моделями и портами и не знает ни об API, ни о других
/// фичах. Данные приходят через [HomeLoader], переходы уходят наружу
/// через [HomeNavigate] — их связывает приложение.
library;

export 'src/domain/home_destination.dart'
    show
        HomeDestination,
        ToAllPromotions,
        ToAllStores,
        ToFeedback,
        ToNotifications,
        ToPrivacyPolicy,
        ToProduct,
        ToPromotion,
        ToStore,
        ToStorePicker;
export 'src/domain/home_models.dart' show HomeData, LoyaltyCard, NearbyStore, Promotion;
export 'src/domain/home_ports.dart' show HomeLoadException, HomeLoader, HomeNavigate;
export 'src/home_screen_factory.dart' show buildHomeScreen;
