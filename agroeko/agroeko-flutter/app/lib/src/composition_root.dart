import 'package:catalog_feature/catalog_feature.dart';
import 'package:demo_server/demo_server.dart';
import 'package:home_feature/home_feature.dart';
import 'package:loyalty_api/loyalty_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_feature/product_feature.dart';
import 'package:ui_kit/ui_kit.dart';

import 'adapters/catalog_api_loaders.dart';
import 'adapters/home_api_loader.dart';
import 'adapters/product_api_loader.dart';
import 'navigation/app_navigation.dart';
import 'navigation/app_router.dart';
import 'navigation/screen_factory.dart';
import 'shell/app_tab.dart';
import 'shell/demo_tabs.dart';

/// Composition root: единственное место, где создаются конкретные классы
/// и связываются модули. Фичи получают только свои порты.
final class AppComposition implements ScreenFactory {
  AppComposition({required LoyaltyApi api, required this.imageResolver})
    : _home = HomeApiLoader(api),
      _catalog = CatalogApiLoader(api),
      _category = CategoryApiLoader(api),
      _product = ProductApiLoader(api);

  /// Демо-сборка: встроенные данные и фото, задержка сети, журнал запросов.
  /// Для настоящего сервера меняются только `api` и `imageResolver`.
  factory AppComposition.demo({Duration latency = const Duration(milliseconds: 450)}) => AppComposition(
    api: LoggingLoyaltyApi(
      SimulatedLatencyApi(const DemoLoyaltyApi(), latency: latency),
      log: debugPrint,
    ),
    imageResolver: resolveDemoImage,
  );

  final HomeLoader _home;
  final CatalogLoader _catalog;
  final CategoryLoader _category;
  final ProductLoader _product;
  final ImageResolver imageResolver;

  final navigation = AppNavigation();
  late final _router = AppRouter(navigation: navigation, screens: this);

  Map<AppTab, Widget> tabScreens() => {
    AppTab.home: buildHomeScreen(loader: _home, navigate: _router.fromHome),
    AppTab.catalog: buildCatalogScreen(loader: _catalog, navigate: _router.fromCatalog),
    AppTab.promotions: DemoTabs.promotions,
    AppTab.profile: DemoTabs.profile,
    AppTab.feedback: DemoTabs.feedback,
  };

  @override
  Widget category({required String categoryId, required String title}) =>
      buildCategoryScreen(categoryId: categoryId, title: title, loader: _category, navigate: _router.fromCatalog);

  @override
  Widget product(String productId) =>
      buildProductScreen(productId: productId, loader: _product, navigate: _router.fromProduct);

  void dispose() => navigation.dispose();
}
