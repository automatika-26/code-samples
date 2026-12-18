import 'package:catalog_feature/src/category/category_state.dart';
import 'package:catalog_feature/src/category/category_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures.dart';

void main() {
  const header = CategoryHeader(id: 'pork', title: 'Свинина');

  testWidgets('показывает подразделы, цены и отметку «Нет в наличии»', (tester) async {
    await _pump(tester, _host(CategoryReady(header, listing: pork), (_) {}));

    expect(find.text('Свинина'), findsOneWidget);
    expect(find.text('Все'), findsOneWidget);
    expect(find.text('Мясо на кости'), findsOneWidget);
    expect(find.text('389\u00A0₽'), findsOneWidget);
    expect(find.text('459\u00A0₽'), findsOneWidget);
    expect(find.text('−15%'), findsOneWidget);
  });

  testWidgets('нажатие на подраздел отправляет его id', (tester) async {
    final events = <CategoryEvent>[];
    await _pump(tester, _host(CategoryReady(header, listing: pork), events.add));

    await tester.tap(find.text('Без кости'));

    expect(events.single, isA<SubcategorySelected>().having((e) => e.subcategoryId, 'id', 'boneless'));
  });

  testWidgets('пустой результат фильтра предлагает сбросить фильтры', (tester) async {
    final events = <CategoryEvent>[];
    final state = CategoryReady(header, listing: pork).withFilter(
      CategoryReady(header, listing: pork).filter.copyWith(subcategoryId: () => 'mince'),
    );
    await _pump(tester, _host(state, events.add));

    await tester.tap(find.text('Сбросить фильтры'));

    expect(find.text('Нет товаров по выбранным фильтрам'), findsOneWidget);
    expect(events.single, isA<FiltersReset>());
  });
}

Widget _host(CategoryState state, ValueChanged<CategoryEvent> onEvent) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: CategoryView(state: state, onEvent: onEvent),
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
