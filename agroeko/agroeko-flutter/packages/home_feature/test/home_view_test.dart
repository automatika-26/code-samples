import 'package:flutter_test/flutter_test.dart';
import 'package:home_feature/home_feature.dart';
import 'package:home_feature/src/presentation/home_state.dart';
import 'package:home_feature/src/presentation/home_view.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures.dart';

void main() {
  testWidgets('показывает баланс, правила программы, акции и магазины', (tester) async {
    await _pump(tester, _host(const HomeReady(homeData), (_) {}));

    expect(find.text('1\u00A0250'), findsOneWidget);
    expect(find.text('Начисляем 5% от покупки'), findsOneWidget);
    expect(find.text('Оплата бонусами до 30%'), findsOneWidget);
    expect(find.text('НЕДЕЛЯ ШЕЙКИ'), findsOneWidget);
    expect(find.text('350\u00A0м'), findsOneWidget);
  });

  testWidgets('нажатие на баннер отправляет PromotionTapped', (tester) async {
    final events = <HomeEvent>[];
    await _pump(tester, _host(const HomeReady(homeData), events.add));

    await tester.tap(find.text('НЕДЕЛЯ ШЕЙКИ'));

    expect(events.single, isA<PromotionTapped>().having((e) => e.promotion.id, 'id', 'neck-week'));
  });

  testWidgets('ошибка предлагает повторить загрузку', (tester) async {
    final events = <HomeEvent>[];
    await _pump(tester, _host(const HomeFailed('Нет связи с сервером'), events.add));

    await tester.tap(find.text('Повторить'));

    expect(find.text('Нет связи с сервером'), findsOneWidget);
    expect(events.single, isA<HomeRetried>());
  });

  test('расстояние до магазина: метры и километры с запятой', () {
    NearbyStore at(int meters) => NearbyStore(
      id: 's',
      address: 'a',
      openingHours: 'h',
      isOpen: true,
      distanceMeters: meters,
    );

    expect(at(350).distanceLabel, '350\u00A0м');
    expect(at(1200).distanceLabel, '1,2\u00A0км');
    expect(at(3000).distanceLabel, '3\u00A0км');
  });
}

Widget _host(HomeState state, ValueChanged<HomeEvent> onEvent) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: HomeView(state: state, onEvent: onEvent),
    ),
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
