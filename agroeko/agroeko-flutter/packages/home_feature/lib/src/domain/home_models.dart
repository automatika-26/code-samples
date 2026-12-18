import 'package:meta/meta.dart';

@immutable
final class HomeData {
  const HomeData({
    required this.card,
    required this.nearestStoreAddress,
    required this.unreadNotifications,
    required this.promotions,
    required this.stores,
  });

  final LoyaltyCard card;
  final String nearestStoreAddress;
  final int unreadNotifications;
  final List<Promotion> promotions;
  final List<NearbyStore> stores;
}

/// Бонусный счёт покупателя. QR-код кодирует номер карты.
@immutable
final class LoyaltyCard {
  const LoyaltyCard({
    required this.cardNumber,
    required this.bonusBalance,
    required this.accrualPercent,
    required this.maxPaymentPercent,
  });

  final String cardNumber;
  final int bonusBalance;
  final int accrualPercent;
  final int maxPaymentPercent;
}

@immutable
final class Promotion {
  const Promotion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.imageUrl,
    this.productId,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final String imageUrl;

  /// Товар акции: баннер ведёт сразу в его карточку.
  final String? productId;
}

@immutable
final class NearbyStore {
  const NearbyStore({
    required this.id,
    required this.address,
    required this.openingHours,
    required this.isOpen,
    required this.distanceMeters,
  });

  final String id;
  final String address;
  final String openingHours;
  final bool isOpen;
  final int distanceMeters;

  /// «350 м», «1,2 км».
  String get distanceLabel {
    if (distanceMeters < 1000) return '$distanceMeters\u00A0м';
    final km = (distanceMeters / 100).round() / 10;
    final text = km == km.roundToDouble() ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
    return '${text.replaceAll('.', ',')}\u00A0км';
  }
}
