import 'package:home_feature/home_feature.dart';
import 'package:loyalty_api/loyalty_api.dart';

import 'api_error_message.dart';

/// Порт главной поверх API: DTO → модели фичи, ошибки API → [HomeLoadException].
final class HomeApiLoader implements HomeLoader {
  const HomeApiLoader(this._api);

  final LoyaltyApi _api;

  @override
  Future<HomeData> load() async {
    try {
      return mapHome(await _api.fetchHome());
    } on ApiException catch (error) {
      throw HomeLoadException(userMessage(error));
    }
  }
}

HomeData mapHome(HomeDto dto) {
  final nearest = dto.stores.where((store) => store.id == dto.nearestStoreId).firstOrNull;
  return HomeData(
    card: LoyaltyCard(
      cardNumber: dto.account.cardNumber,
      bonusBalance: dto.account.bonusBalance,
      accrualPercent: dto.account.accrualPercent,
      maxPaymentPercent: dto.account.maxPaymentPercent,
    ),
    nearestStoreAddress: nearest?.address ?? 'Выберите магазин',
    unreadNotifications: dto.unreadNotifications,
    promotions: [
      for (final promotion in dto.promotions)
        Promotion(
          id: promotion.id,
          title: promotion.title,
          subtitle: promotion.subtitle,
          badge: promotion.badge,
          imageUrl: promotion.imageUrl,
          productId: promotion.productId,
        ),
    ],
    stores: [
      for (final store in dto.stores)
        NearbyStore(
          id: store.id,
          address: store.address,
          openingHours: store.openingHours,
          isOpen: store.isOpen,
          distanceMeters: store.distanceMeters,
        ),
    ],
  );
}
