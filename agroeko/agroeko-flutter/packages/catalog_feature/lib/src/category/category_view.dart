import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../widgets/filter_pill.dart';
import '../widgets/product_tile.dart';
import 'category_state.dart';

class CategoryView extends StatelessWidget {
  const CategoryView({super.key, required this.state, required this.onEvent});

  final CategoryState state;
  final ValueChanged<CategoryEvent> onEvent;

  @override
  Widget build(BuildContext context) => StatusBarScrim(
    // Material даёт тексту стиль по умолчанию: экран открывается вне Scaffold.
    child: Material(
      color: AppColors.background,
      child: Column(
        children: [
          BrandHero(
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: SizedBox(
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      GlassIconButton(
                        icon: LucideIcons.arrowLeft,
                        semanticLabel: 'Назад',
                        onTap: () => onEvent(const CategoryBackTapped()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.header.title,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.headerTitle.copyWith(color: AppColors.surface),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GlassIconButton(
                        icon: LucideIcons.search,
                        semanticLabel: 'Поиск в разделе',
                        onTap: () => onEvent(const CategorySearchTapped()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: switch (state) {
              CategoryInProgress() => const LoadingView(),
              CategoryFailed(:final message) => ErrorView(
                message: message,
                onRetry: () => onEvent(const CategoryRetried()),
              ),
              final CategoryReady ready => _ProductList(state: ready, onEvent: onEvent),
            },
          ),
        ],
      ),
    ),
  );
}

class _ProductList extends StatelessWidget {
  const _ProductList({required this.state, required this.onEvent});

  final CategoryReady state;
  final ValueChanged<CategoryEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final filter = state.filter;
    final subcategories = state.listing.subcategories;
    final products = state.visibleProducts;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          sliver: SliverList.list(
            children: [
              if (subcategories.isNotEmpty) ...[
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final (id, title) in [(null, 'Все'), for (final s in subcategories) (s.id, s.title)]) ...[
                        if (id != null) const SizedBox(width: 8),
                        FilterPill(
                          label: title,
                          selected: filter.subcategoryId == id,
                          onTap: () => onEvent(SubcategorySelected(id)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Tappable(
                      onTap: () => onEvent(const SortToggled()),
                      semanticLabel: 'Сортировка: ${filter.sort.label}',
                      child: Row(
                        children: [
                          const Icon(LucideIcons.arrowDownUp, size: 16, color: AppColors.green),
                          const SizedBox(width: 6),
                          Text(filter.sort.label, style: AppText.strong14.copyWith(color: AppColors.green)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    FilterPill(
                      label: 'В наличии',
                      compact: true,
                      selected: filter.onlyInStock,
                      onTap: () => onEvent(const InStockToggled()),
                    ),
                    const SizedBox(width: 8),
                    FilterPill(
                      label: 'Акция',
                      compact: true,
                      selected: filter.onlyOnSale,
                      onTap: () => onEvent(const OnSaleToggled()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (products.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(
              filtered: !filter.isDefault,
              onReset: () => onEvent(const FiltersReset()),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + MediaQuery.paddingOf(context).bottom),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: ProductTile.height,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) => ProductTile(
                key: ValueKey(products[index].id),
                product: products[index],
                onTap: () => onEvent(ProductTapped(products[index].id)),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered, required this.onReset});

  final bool filtered;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(LucideIcons.packageOpen, size: 36, color: AppColors.muted),
        const SizedBox(height: 12),
        Text(
          filtered ? 'Нет товаров по выбранным фильтрам' : 'В этом разделе пока нет товаров',
          textAlign: TextAlign.center,
          style: AppText.body15.copyWith(color: AppColors.muted),
        ),
        if (filtered) ...[
          const SizedBox(height: 16),
          Tappable(
            onTap: onReset,
            child: Text('Сбросить фильтры', style: AppText.strong14.copyWith(color: AppColors.green)),
          ),
        ],
      ],
    ),
  );
}
