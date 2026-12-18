import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  test('стоимость упаковки — вес × цена за кг, до копейки', () {
    final vacuum = shank().packages.first;

    expect(vacuum.approximateCost(32900), 82250);
    expect(shank().packages.last.approximateCost(32900), 493500);
  });

  test('для штучного товара цена килограмма берётся из perKilogram', () {
    expect(goulash.price.kilogramAmount, 69800);
    expect(shank().price.kilogramAmount, 32900);
  });

  test('скидка считается от старой цены', () {
    expect(goulash.price.discountPercent, 20);
    expect(shank().price.discountPercent, isNull);
  });

  test('срок акции — в формате ДД.ММ.ГГГГ', () {
    expect(goulash.promotion!.validityLabel, 'Акция действует до 25.12.2026');
  });
}
