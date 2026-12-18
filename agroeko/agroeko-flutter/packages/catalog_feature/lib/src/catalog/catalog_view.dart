import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../domain/catalog_models.dart';
import '../widgets/category_tile_view.dart';
import 'catalog_state.dart';

class CatalogView extends StatelessWidget {
  const CatalogView({super.key, required this.state, required this.onEvent});

  final CatalogState state;
  final ValueChanged<CatalogEvent> onEvent;

  @override
  Widget build(BuildContext context) => StatusBarScrim(
    child: Column(
      children: [
        _CatalogHero(
          overview: switch (state) {
            CatalogReady(:final overview) => overview,
            _ => null,
          },
          onEvent: onEvent,
        ),
        Expanded(
          child: switch (state) {
            CatalogInProgress() => const LoadingView(),
            CatalogFailed(:final message) => ErrorView(
              message: message,
              onRetry: () => onEvent(const CatalogRetried()),
            ),
            CatalogReady(:final overview) => GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 150,
              ),
              itemCount: overview.categories.length,
              itemBuilder: (context, index) {
                final tile = overview.categories[index];
                return CategoryTileView(tile: tile, onTap: () => onEvent(CategoryTapped(tile)));
              },
            ),
          },
        ),
      ],
    ),
  );
}

class _CatalogHero extends StatelessWidget {
  const _CatalogHero({required this.overview, required this.onEvent});

  final CatalogOverview? overview;
  final ValueChanged<CatalogEvent> onEvent;

  @override
  Widget build(BuildContext context) => BrandHero(
    child: Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Каталог', style: AppText.screenTitle.copyWith(color: AppColors.surface)),
                NotificationBellButton(
                  unreadCount: overview?.unreadNotifications ?? 0,
                  onTap: () => onEvent(const CatalogNotificationsTapped()),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Tappable(
                  onTap: () => onEvent(const CatalogStorePickerTapped()),
                  semanticLabel: 'Выбрать магазин',
                  child: Row(
                    children: [
                      const Icon(LucideIcons.mapPin, size: 20, color: AppColors.lime),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Цены и наличие в магазине',
                              style: AppText.caption12.copyWith(color: AppColors.onGreenMuted),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              overview?.storeAddress ?? ' ',
                              style: AppText.title15.copyWith(color: AppColors.surface),
                            ),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.lime),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Tappable(
                  onTap: () => onEvent(const CatalogSearchTapped()),
                  semanticLabel: 'Поиск товаров',
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, size: 20, color: AppColors.muted),
                        const SizedBox(width: 10),
                        Text('Поиск товаров', style: AppText.body15.copyWith(color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
