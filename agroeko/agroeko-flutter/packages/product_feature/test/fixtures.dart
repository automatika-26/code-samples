import 'package:product_feature/product_feature.dart';

ProductDetails shank({List<PackageOption>? packages}) => ProductDetails(
  id: 'shank',
  title: 'Голяшка свиная',
  breadcrumbs: const ['Свинина', 'Мясо на кости'],
  subtitle: 'Вес на кассе, цена за 1 кг',
  imageUrls: const ['shank.jpg', 'pack.jpg'],
  price: const Price(amount: 32900, unit: PriceUnit.kilogram),
  packages:
      packages ??
      const [
        PackageOption(id: 'vacuum', title: 'Вакуумный пакет', details: '≈ 2,5 кг', weightGrams: 2500),
        PackageOption(id: 'box', title: 'Гофрокороб', details: '15 кг, 6 пакетов', weightGrams: 15000),
      ],
  availability: const Availability(inStock: true, storeAddress: 'ул. Плехановская, 22', otherStoresCount: 8),
  description: 'Часть свиной туши.',
  composition: 'свинина',
  cut: const CutInfo(imageUrl: 'cut.png', title: 'Часть туши', caption: 'Голень или предплечье'),
  storage: const [StorageNote(kind: StorageKind.shelfLife, text: 'Срок хранения — не более 21 суток')],
);

final goulash = ProductDetails(
  id: 'goulash',
  title: 'Гуляш из свинины',
  breadcrumbs: const ['Свинина', 'Полуфабрикаты'],
  subtitle: 'Охлаждённый, упаковка 400 г',
  imageUrls: const ['goulash.jpg'],
  price: const Price(amount: 27900, oldAmount: 34900, unit: PriceUnit.pack, perKilogram: 69800),
  promotion: ProductPromotion(id: 'neck-week', title: 'Неделя шейки', validUntil: DateTime(2026, 12, 25)),
  packages: const [],
  availability: const Availability(inStock: true, storeAddress: 'ул. Плехановская, 22', otherStoresCount: 1),
  description: 'Кусочки свинины без кости.',
  composition: 'свинина',
  nutrition: const Nutrition(proteins: 13, fats: 32, carbohydrates: 0, kcal: 340),
  storage: const [],
);
