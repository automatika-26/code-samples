import 'package:meta/meta.dart';

import 'json.dart';

@immutable
final class HomeDto {
  const HomeDto({
    required this.account,
    required this.nearestStoreId,
    required this.unreadNotifications,
    required this.promotions,
    required this.stores,
  });

  factory HomeDto.fromJson(Json json) => HomeDto(
    account: LoyaltyAccountDto.fromJson(json.readObject('account')),
    nearestStoreId: json.read<String>('nearestStoreId'),
    unreadNotifications: json.read<int>('unreadNotifications'),
    promotions: json.readList('promotions', PromotionDto.fromJson),
    stores: json.readList('stores', StoreDto.fromJson),
  );

  final LoyaltyAccountDto account;
  final String nearestStoreId;
  final int unreadNotifications;
  final List<PromotionDto> promotions;
  final List<StoreDto> stores;
}

@immutable
final class LoyaltyAccountDto {
  const LoyaltyAccountDto({
    required this.cardNumber,
    required this.bonusBalance,
    required this.accrualPercent,
    required this.maxPaymentPercent,
  });

  factory LoyaltyAccountDto.fromJson(Json json) => LoyaltyAccountDto(
    cardNumber: json.read<String>('cardNumber'),
    bonusBalance: json.read<int>('bonusBalance'),
    accrualPercent: json.read<int>('accrualPercent'),
    maxPaymentPercent: json.read<int>('maxPaymentPercent'),
  );

  final String cardNumber;
  final int bonusBalance;
  final int accrualPercent;
  final int maxPaymentPercent;
}

@immutable
final class PromotionDto {
  const PromotionDto({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.imageUrl,
    this.productId,
  });

  factory PromotionDto.fromJson(Json json) => PromotionDto(
    id: json.read<String>('id'),
    title: json.read<String>('title'),
    subtitle: json.read<String>('subtitle'),
    badge: json.read<String>('badge'),
    imageUrl: json.read<String>('imageUrl'),
    productId: json.readOptional<String>('productId'),
  );

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final String imageUrl;
  final String? productId;
}

@immutable
final class StoreDto {
  const StoreDto({
    required this.id,
    required this.address,
    required this.openingHours,
    required this.isOpen,
    required this.distanceMeters,
  });

  factory StoreDto.fromJson(Json json) => StoreDto(
    id: json.read<String>('id'),
    address: json.read<String>('address'),
    openingHours: json.read<String>('openingHours'),
    isOpen: json.read<bool>('isOpen'),
    distanceMeters: json.read<int>('distanceMeters'),
  );

  final String id;
  final String address;
  final String openingHours;
  final bool isOpen;
  final int distanceMeters;
}
