import 'package:agroeco_app/src/navigation/app_navigation.dart';
import 'package:agroeco_app/src/navigation/app_router.dart';
import 'package:agroeco_app/src/navigation/screen_factory.dart';
import 'package:agroeco_app/src/shell/app_tab.dart';
import 'package:catalog_feature/catalog_feature.dart' as catalog;
import 'package:flutter_test/flutter_test.dart';
import 'package:home_feature/home_feature.dart' as home;
import 'package:material_ui/material_ui.dart';
import 'package:product_feature/product_feature.dart' as product;

void main() {
  testWidgets('товар с главной открывается поверх вкладок', (tester) async {
    final sut = await _pumpRouter(tester);

    sut.router.fromHome(const home.ToProduct('shank'));
    await tester.pumpAndSettle();

    expect(find.text('product shank'), findsOneWidget);
  });

  testWidgets('раздел каталога открывается с заголовком, «назад» закрывает его', (tester) async {
    final sut = await _pumpRouter(tester);

    sut.router.fromCatalog(const catalog.ToCategory(categoryId: 'pork', title: 'Свинина'));
    await tester.pumpAndSettle();
    expect(find.text('category pork Свинина'), findsOneWidget);

    sut.router.fromProduct(const product.ProductBack());
    await tester.pumpAndSettle();
    expect(find.text('category pork Свинина'), findsNothing);
  });

  testWidgets('«Оставьте отзыв» переключает вкладку', (tester) async {
    final sut = await _pumpRouter(tester);

    sut.router.fromHome(const home.ToFeedback());

    expect(sut.navigation.currentTab.value, AppTab.feedback);
  });

  testWidgets('раздел вне примера — подсказка, а не пустой экран', (tester) async {
    final sut = await _pumpRouter(tester);

    sut.router.fromCatalog(const catalog.ToSearch());
    await tester.pump();

    expect(find.text('Поиск — в полной версии приложения'), findsOneWidget);
  });
}

Future<({AppRouter router, AppNavigation navigation})> _pumpRouter(WidgetTester tester) async {
  final navigation = AppNavigation();
  addTearDown(navigation.dispose);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigation.navigatorKey,
      scaffoldMessengerKey: navigation.messengerKey,
      home: const Scaffold(body: Text('shell')),
    ),
  );
  final router = AppRouter(navigation: navigation, screens: const _LabelScreens());
  return (router: router, navigation: navigation);
}

/// Экраны-заглушки: роутер проверяется без фич.
final class _LabelScreens implements ScreenFactory {
  const _LabelScreens();

  @override
  Widget category({required String categoryId, required String title}) =>
      Scaffold(body: Text('category $categoryId $title'));

  @override
  Widget product(String productId) => Scaffold(body: Text('product $productId'));
}
