import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_feature/src/presentation/product_state.dart';
import 'package:product_feature/src/presentation/product_view.dart';

import 'fixtures.dart';

void main() {
  testWidgets('весовой товар: цена за кг, упаковки с расчётом, схема разделки', (tester) async {
    await _pump(tester, _host(ProductReady(shank()), (_) {}));

    expect(find.text('ГОЛЯШКА СВИНАЯ'), findsOneWidget);
    expect(find.text('329\u00A0₽'), findsOneWidget);
    expect(find.text('за 1 кг'), findsOneWidget);
    expect(find.text('≈\u00A0823\u00A0₽'), findsOneWidget);
    expect(find.text('≈\u00A04\u00A0935\u00A0₽'), findsOneWidget);
    expect(find.text('Есть в 8 магазинах'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Голень или предплечье'), 200, scrollable: _page);
    expect(find.text('Голень или предплечье'), findsOneWidget);
  });

  testWidgets('товар по акции: старая цена, цена за кг, плашка акции и КБЖУ', (tester) async {
    await _pump(tester, _host(ProductReady(goulash), (_) {}));

    expect(find.text('−20%'), findsOneWidget);
    expect(find.text('349\u00A0₽'), findsOneWidget);
    expect(find.text('698\u00A0₽ за 1 кг'), findsOneWidget);
    expect(find.text('Акция действует до 25.12.2026'), findsOneWidget);
    expect(find.text('Есть в 1 магазине'), findsOneWidget);
    expect(find.text('Упаковка'), findsNothing);
    await tester.scrollUntilVisible(find.text('340'), 200, scrollable: _page);
    expect(find.text('32\u00A0г'), findsOneWidget);
  });

  testWidgets('нажатие на упаковку отправляет её id', (tester) async {
    final events = <ProductEvent>[];
    await _pump(tester, _host(ProductReady(shank()), events.add));

    await tester.tap(find.text('Гофрокороб'));

    expect(events.single, isA<PackageSelected>().having((e) => e.packageId, 'id', 'box'));
  });
}

/// Вертикальная прокрутка страницы, а не галерея фото.
final _page = find.byType(Scrollable).first;

Widget _host(ProductState state, ValueChanged<ProductEvent> onEvent) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: ProductView(state: state, onEvent: onEvent),
  ),
);

/// Экран iPhone 390×844 pt.
Future<void> _pump(WidgetTester tester, Widget widget) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(widget);
}
