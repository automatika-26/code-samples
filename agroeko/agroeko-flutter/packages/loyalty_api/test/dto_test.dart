import 'package:loyalty_api/loyalty_api.dart';
import 'package:test/test.dart';

void main() {
  group('ProductDto.fromJson', () {
    test('читает обязательные и необязательные поля', () {
      final dto = ProductDto.fromJson(productJson());

      expect(dto.title, 'Гуляш из свинины');
      expect(dto.unit, PriceUnitDto.pack);
      expect(dto.oldPriceKopecks, 34900);
      expect(dto.promotion?.validUntil, DateTime(2026, 12, 25));
      expect(dto.nutrition?.kcal, 340);
      expect(dto.cut, isNull);
      expect(dto.storage.single.kind, StorageKindDto.temperature);
    });

    test('неверный тип поля — ApiFormatException с именем поля', () {
      final json = productJson()..['priceKopecks'] = '279';

      expect(
        () => ProductDto.fromJson(json),
        throwsA(isA<ApiFormatException>().having((e) => e.message, 'message', contains('priceKopecks'))),
      );
    });

    test('неизвестное значение перечисления — ApiFormatException', () {
      final json = productJson()..['unit'] = 'piece';

      expect(() => ProductDto.fromJson(json), throwsA(isA<ApiFormatException>()));
    });
  });

  group('CategoryDto.fromJson', () {
    test('читает подразделы и товары', () {
      final dto = CategoryDto.fromJson({
        'id': 'pork',
        'title': 'Свинина',
        'subcategories': [
          {'id': 'bone-in', 'title': 'Мясо на кости'},
        ],
        'products': [
          {
            'id': 'shank',
            'title': 'Голяшка свиная',
            'imageUrl': 'shank.jpg',
            'priceKopecks': 32900,
            'unit': 'kilogram',
            'inStock': true,
            'subcategoryIds': ['bone-in'],
          },
        ],
      });

      expect(dto.subcategories.single.title, 'Мясо на кости');
      expect(dto.products.single.oldPriceKopecks, isNull);
      expect(dto.products.single.subcategoryIds, ['bone-in']);
    });
  });
}

Map<String, Object?> productJson() => {
  'id': 'goulash',
  'title': 'Гуляш из свинины',
  'breadcrumbs': ['Свинина', 'Полуфабрикаты'],
  'subtitle': 'Охлаждённый, упаковка 400 г',
  'imageUrls': ['goulash.jpg'],
  'priceKopecks': 27900,
  'oldPriceKopecks': 34900,
  'unit': 'pack',
  'pricePerKgKopecks': 69800,
  'promotion': {'id': 'neck-week', 'title': 'Неделя шейки', 'validUntil': '2026-12-25'},
  'packages': <Object?>[],
  'availability': {'inStock': true, 'storeAddress': 'ул. Плехановская, 22', 'otherStoresCount': 12},
  'description': 'Кусочки свинины без кости.',
  'composition': 'свинина',
  'nutrition': {'proteins': 13, 'fats': 32, 'carbohydrates': 0, 'kcal': 340},
  'storage': [
    {'kind': 'temperature', 'text': 'При температуре от −1,5 до +4 °C'},
  ],
};
