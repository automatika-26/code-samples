import 'package:udf/udf.dart';

import '../domain/home_destination.dart';
import 'home_state.dart';

final class HomeReducer implements Reducer<HomeState, HomeEvent, HomeEffect> {
  const HomeReducer();

  @override
  (HomeState, HomeEffect?) reduce(HomeState state, HomeEvent event) => switch (event) {
    HomeAppeared() || HomeRetried() => (const HomeInProgress(), const LoadHome()),
    HomeLoaded(:final data) => (HomeReady(data), null),
    HomeLoadFailed(:final message) => (HomeFailed(message), null),
    PromoPageChanged(:final page) => switch (state) {
      HomeReady(:final data) => (HomeReady(data, promoPage: page), null),
      _ => (state, null),
    },
    PromotionTapped(:final promotion) => (
      state,
      Navigate(switch (promotion.productId) {
        final productId? => ToProduct(productId),
        null => ToPromotion(promotion.id),
      }),
    ),
    StoreTapped(:final store) => (state, Navigate(ToStore(store.id))),
    StorePickerTapped() => (state, const Navigate(ToStorePicker())),
    NotificationsTapped() => (state, const Navigate(ToNotifications())),
    AllPromotionsTapped() => (state, const Navigate(ToAllPromotions())),
    AllStoresTapped() => (state, const Navigate(ToAllStores())),
    FeedbackTapped() => (state, const Navigate(ToFeedback())),
    PrivacyPolicyTapped() => (state, const Navigate(ToPrivacyPolicy())),
  };
}
