import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'home_state.dart';
import 'widgets/home_hero.dart';
import 'widgets/promo_carousel.dart';
import 'widgets/stores_list.dart';

/// Главная без собственного состояния: рисует [state], отдаёт события.
class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.state, required this.onEvent});

  final HomeState state;
  final ValueChanged<HomeEvent> onEvent;

  @override
  Widget build(BuildContext context) => StatusBarScrim(
    child: switch (state) {
      HomeInProgress() => const _Placeholder(child: LoadingView()),
      HomeFailed(:final message) => _Placeholder(
        child: ErrorView(message: message, onRetry: () => onEvent(const HomeRetried())),
      ),
      HomeReady(:final data, :final promoPage) => ListView(
        padding: EdgeInsets.zero,
        children: [
          HomeHero(
            data: data,
            onStorePicker: () => onEvent(const StorePickerTapped()),
            onNotifications: () => onEvent(const NotificationsTapped()),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(title: 'Акции', onShowAll: () => onEvent(const AllPromotionsTapped())),
          ),
          const SizedBox(height: 14),
          PromoCarousel(
            promotions: data.promotions,
            page: promoPage,
            onPageChanged: (page) => onEvent(PromoPageChanged(page)),
            onTap: (promotion) => onEvent(PromotionTapped(promotion)),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                SectionHeader(title: 'Магазины рядом', onShowAll: () => onEvent(const AllStoresTapped())),
                const SizedBox(height: 14),
                StoresList(stores: data.stores, onTap: (store) => onEvent(StoreTapped(store))),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Оставьте отзыв',
                  icon: LucideIcons.messageSquareHeart,
                  onTap: () => onEvent(const FeedbackTapped()),
                ),
                const SizedBox(height: 16),
                Tappable(
                  onTap: () => onEvent(const PrivacyPolicyTapped()),
                  child: Text('Политика конфиденциальности', style: AppText.caption13.copyWith(color: AppColors.muted)),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    },
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BrandHero(child: SizedBox(height: MediaQuery.paddingOf(context).top + 62, width: double.infinity)),
      Expanded(child: child),
    ],
  );
}
