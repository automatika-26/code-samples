import 'package:catalog_feature/catalog_feature.dart' as catalog;
import 'package:home_feature/home_feature.dart' as home;
import 'package:product_feature/product_feature.dart' as product;

import '../shell/app_tab.dart';
import 'app_navigation.dart';
import 'screen_factory.dart';

/// Единственное место, которое знает, куда ведёт каждый переход фич.
///
/// Фичи сообщают намерение («открыть товар»), роутер решает: открыть экран,
/// переключить вкладку или сказать, что раздела в примере нет.
/// Переключатели исчерпывающие: новый переход в фиче не соберётся,
/// пока его не обработают здесь.
final class AppRouter {
  AppRouter({required this._navigation, required this._screens});

  final AppNavigation _navigation;
  final ScreenFactory _screens;

  void fromHome(home.HomeDestination destination) => switch (destination) {
    home.ToProduct(:final productId) => _navigation.push(_screens.product(productId)),
    home.ToPromotion() => _notInDemo('Страница акции'),
    home.ToAllPromotions() => _navigation.selectTab(AppTab.promotions),
    home.ToFeedback() => _navigation.selectTab(AppTab.feedback),
    home.ToStore() || home.ToAllStores() => _notInDemo('Карта магазинов'),
    home.ToStorePicker() => _notInDemo('Выбор магазина'),
    home.ToNotifications() => _notInDemo('Уведомления'),
    home.ToPrivacyPolicy() => _notInDemo('Политика конфиденциальности'),
  };

  void fromCatalog(catalog.CatalogDestination destination) => switch (destination) {
    catalog.ToCategory(:final categoryId, :final title) => _navigation.push(
      _screens.category(categoryId: categoryId, title: title),
    ),
    catalog.ToProduct(:final productId) => _navigation.push(_screens.product(productId)),
    catalog.CatalogBack() => _navigation.pop(),
    catalog.ToSearch() => _notInDemo('Поиск'),
    catalog.ToStorePicker() => _notInDemo('Выбор магазина'),
    catalog.ToNotifications() => _notInDemo('Уведомления'),
  };

  void fromProduct(product.ProductDestination destination) => switch (destination) {
    product.ProductBack() => _navigation.pop(),
    product.ToPromotion() => _notInDemo('Страница акции'),
    product.ToStoresAvailability() => _notInDemo('Наличие в магазинах'),
  };

  void _notInDemo(String section) => _navigation.showNotice('$section — в полной версии приложения');
}
