import 'package:agroeco_app/src/agroeco_app.dart';
import 'package:agroeco_app/src/composition_root.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ui_kit/ui_kit.dart';

/// Сквозной сценарий на симуляторе: главная → каталог → «Свинина» →
/// «Мясо на кости» → голяшка → упаковка; затем акция с главной.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    // Даём закончиться анимациям нажатия до снимка.
    await tester.pump(const Duration(milliseconds: 400));
    await binding.takeScreenshot(name);
  }

  testWidgets('покупатель находит голяшку через каталог и выбирает упаковку', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(AgroecoApp(composition: AppComposition.demo(latency: Duration.zero)));
    await tester.pumpAndSettle();
    expect(find.text('МОИ БОНУСЫ'), findsOneWidget);
    await shot(tester, '01-home');

    await tester.tap(find.text('Каталог').last);
    await shot(tester, '02-catalog');

    await tester.tap(find.text('Свинина'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мясо на кости'));
    await shot(tester, '03-category');

    await tester.tap(find.text('Голяшка свиная'));
    await tester.pumpAndSettle();
    expect(find.text('ГОЛЯШКА СВИНАЯ'), findsOneWidget);
    await shot(tester, '04-product-shank');

    await tester.tap(find.text('Гофрокороб'));
    await shot(tester, '05-product-shank-box');

    await tester.drag(find.text('ГОЛЯШКА СВИНАЯ'), const Offset(0, -700));
    await shot(tester, '06-product-shank-details');

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(LucideIcons.arrowLeft).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Главная').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('НЕДЕЛЯ ШЕЙКИ'));
    await tester.pumpAndSettle();
    expect(find.text('ГУЛЯШ ИЗ СВИНИНЫ'), findsOneWidget);
    await shot(tester, '07-product-goulash');

    await tester.drag(find.text('ГУЛЯШ ИЗ СВИНИНЫ'), const Offset(0, -700));
    await shot(tester, '08-product-goulash-details');
  });
}
