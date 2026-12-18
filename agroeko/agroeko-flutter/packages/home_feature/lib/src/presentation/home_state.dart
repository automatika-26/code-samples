import 'package:meta/meta.dart';

import '../domain/home_destination.dart';
import '../domain/home_models.dart';

@immutable
sealed class HomeState {
  const HomeState();
}

final class HomeInProgress extends HomeState {
  const HomeInProgress();
}

final class HomeReady extends HomeState {
  const HomeReady(this.data, {this.promoPage = 0});

  final HomeData data;
  final int promoPage;
}

final class HomeFailed extends HomeState {
  const HomeFailed(this.message);
  final String message;
}

@immutable
sealed class HomeEvent {
  const HomeEvent();
}

final class HomeAppeared extends HomeEvent {
  const HomeAppeared();
}

final class HomeRetried extends HomeEvent {
  const HomeRetried();
}

final class HomeLoaded extends HomeEvent {
  const HomeLoaded(this.data);
  final HomeData data;
}

final class HomeLoadFailed extends HomeEvent {
  const HomeLoadFailed(this.message);
  final String message;
}

final class PromoPageChanged extends HomeEvent {
  const PromoPageChanged(this.page);
  final int page;
}

final class PromotionTapped extends HomeEvent {
  const PromotionTapped(this.promotion);
  final Promotion promotion;
}

final class StoreTapped extends HomeEvent {
  const StoreTapped(this.store);
  final NearbyStore store;
}

final class StorePickerTapped extends HomeEvent {
  const StorePickerTapped();
}

final class NotificationsTapped extends HomeEvent {
  const NotificationsTapped();
}

final class AllPromotionsTapped extends HomeEvent {
  const AllPromotionsTapped();
}

final class AllStoresTapped extends HomeEvent {
  const AllStoresTapped();
}

final class FeedbackTapped extends HomeEvent {
  const FeedbackTapped();
}

final class PrivacyPolicyTapped extends HomeEvent {
  const PrivacyPolicyTapped();
}

@immutable
sealed class HomeEffect {
  const HomeEffect();
}

final class LoadHome extends HomeEffect {
  const LoadHome();

  @override
  bool operator ==(Object other) => other is LoadHome;

  @override
  int get hashCode => (LoadHome).hashCode;
}

final class Navigate extends HomeEffect {
  const Navigate(this.destination);
  final HomeDestination destination;

  @override
  bool operator ==(Object other) => other is Navigate && other.destination == destination;

  @override
  int get hashCode => destination.hashCode;
}
