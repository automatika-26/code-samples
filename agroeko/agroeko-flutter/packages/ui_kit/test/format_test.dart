import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  group('formatRub', () {
    test('округляет копейки и разделяет тысячи неразрывным пробелом', () {
      expect(formatRub(493500), '4\u00A0935\u00A0₽');
      expect(formatRub(82250), '823\u00A0₽');
      expect(formatRub(27900), '279\u00A0₽');
    });

    test('приблизительная сумма начинается со знака ≈', () {
      expect(formatRub(82250, approximate: true), '≈\u00A0823\u00A0₽');
    });

    test('миллионы делятся на три группы', () {
      expect(formatRub(123456700), '1\u00A0234\u00A0567\u00A0₽');
    });
  });

  group('pluralRu', () {
    String stores(int n) => pluralRu(n, one: 'магазине', few: 'магазинах', many: 'магазинах');
    String bonuses(int n) => pluralRu(n, one: 'бонус', few: 'бонуса', many: 'бонусов');

    test('выбирает форму по последней цифре', () {
      expect(bonuses(1), 'бонус');
      expect(bonuses(3), 'бонуса');
      expect(bonuses(5), 'бонусов');
      expect(bonuses(21), 'бонус');
      expect(stores(1), 'магазине');
      expect(stores(12), 'магазинах');
    });

    test('11–14 всегда во множественной форме', () {
      expect(bonuses(11), 'бонусов');
      expect(bonuses(112), 'бонусов');
      expect(bonuses(114), 'бонусов');
    });
  });
}
