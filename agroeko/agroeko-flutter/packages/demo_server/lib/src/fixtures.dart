/// Ответы демо-сервера в формате JSON API.
///
/// Товар описан один раз; краткие карточки для списков строятся из него,
/// поэтому цена и наличие в списке и в карточке не разойдутся.
library;

import 'demo_images.dart';

typedef Json = Map<String, Object?>;

String _image(String name) => '$demoImageScheme://$name';

const _storeId = 'plekhanovskaya-22';
const _storeAddress = 'ул. Плехановская, 22';

const _chilled = {'kind': 'temperature', 'text': 'При температуре от −1,5 до +4 °C'};
const _shelfLife21 = {'kind': 'shelfLife', 'text': 'Срок хранения — не более 21 суток'};

Json home() => {
  'account': {
    'cardNumber': '2900 0012 5038 7741',
    'bonusBalance': 1250,
    'accrualPercent': 5,
    'maxPaymentPercent': 30,
  },
  'nearestStoreId': _storeId,
  'unreadNotifications': 3,
  'promotions': [
    {
      'id': 'neck-week',
      'title': 'Неделя шейки',
      'subtitle': '−20% на стейки и гуляш из свинины',
      'badge': 'до 25.12.2026',
      'imageUrl': _image('promo-steak.jpg'),
      'productId': 'goulash',
    },
    {
      'id': 'grill-ribs',
      'title': 'Рёбра для гриля',
      'subtitle': '−15% на рёбра свиные с корейки',
      'badge': 'до 31.12.2026',
      'imageUrl': _image('cat-tile-grill.jpg'),
      'productId': 'loin-ribs',
    },
    {
      'id': 'double-bonus',
      'title': 'Бонусы ×2',
      'subtitle': 'Двойное начисление за покупки в субботу и воскресенье',
      'badge': 'каждые выходные',
      'imageUrl': _image('promo-farm.jpg'),
    },
  ],
  'stores': [
    {
      'id': _storeId,
      'address': _storeAddress,
      'openingHours': 'Ежедневно 08:00–22:00',
      'isOpen': true,
      'distanceMeters': 350,
    },
    {
      'id': 'moskovsky-97',
      'address': 'Московский пр-т, 97',
      'openingHours': 'Ежедневно 08:00–23:00',
      'isOpen': true,
      'distanceMeters': 1200,
    },
  ],
};

Json catalog() => {
  'store': {'id': _storeId, 'address': _storeAddress},
  'unreadNotifications': 3,
  'categories': [
    {'id': 'promo', 'title': 'Товары по акции', 'kind': 'promo'},
    {'id': 'pork', 'title': 'Свинина', 'kind': 'regular', 'imageUrl': _image('cat-tile-pork.jpg')},
    {'id': 'semi', 'title': 'Полуфабрикаты', 'kind': 'regular', 'imageUrl': _image('product-gulyash.jpg')},
    {'id': 'duroc', 'title': 'Стейки Duroc', 'kind': 'regular', 'imageUrl': _image('cat-tile-duroc.jpg')},
    {'id': 'offal', 'title': 'Субпродукты', 'kind': 'regular', 'imageUrl': _image('cat-tile-offal.jpg')},
    {'id': 'grill', 'title': 'Для гриля', 'kind': 'regular', 'imageUrl': _image('cat-tile-grill.jpg')},
  ],
};

typedef _Category = ({String title, List<Json> subcategories, List<String> productIds});

final Map<String, _Category> _categories = {
  'promo': (title: 'Товары по акции', subcategories: [], productIds: ['goulash', 'loin-ribs']),
  'pork': (
    title: 'Свинина',
    subcategories: [
      {'id': 'bone-in', 'title': 'Мясо на кости'},
      {'id': 'boneless', 'title': 'Без кости'},
      {'id': 'mince', 'title': 'Фарш'},
      {'id': 'half-carcass', 'title': 'Полутуши'},
    ],
    productIds: ['knuckle', 'shank', 'loin-ribs', 'shoulder-ribs', 'loin-on-bone', 'belly-on-bone', 'goulash'],
  ),
  'semi': (title: 'Полуфабрикаты', subcategories: [], productIds: ['goulash']),
  'duroc': (title: 'Стейки Duroc', subcategories: [], productIds: []),
  'offal': (title: 'Субпродукты', subcategories: [], productIds: []),
  'grill': (title: 'Для гриля', subcategories: [], productIds: ['loin-ribs', 'shoulder-ribs']),
};

Json? category(String id) {
  final category = _categories[id];
  if (category == null) return null;
  return {
    'id': id,
    'title': category.title,
    'subcategories': category.subcategories,
    'products': [for (final productId in category.productIds) _summary(_products[productId]!)],
  };
}

Json? product(String id) => _products[id];

Json _summary(Json product) {
  final availability = product['availability']! as Json;
  return {
    'id': product['id'],
    'title': product['title'],
    'imageUrl': (product['imageUrls']! as List<Object?>).first,
    'priceKopecks': product['priceKopecks'],
    'oldPriceKopecks': product['oldPriceKopecks'],
    'unit': product['unit'],
    'packLabel': product['packLabel'],
    'inStock': availability['inStock'],
    'subcategoryIds': product['subcategoryIds'],
  };
}

Json _weighted({
  required String id,
  required String title,
  required String subcategoryId,
  required String subcategory,
  required String image,
  required int price,
  int? oldPrice,
  Json? promotion,
  required String description,
  required List<Json> packages,
  bool inStock = true,
  required int otherStores,
  Json? cut,
}) => {
  'id': id,
  'title': title,
  'breadcrumbs': ['Свинина', subcategory],
  'subcategoryIds': [subcategoryId],
  'subtitle': 'Вес на кассе, цена за 1 кг',
  'imageUrls': [_image(image), for (final package in packages) ?package['imageUrl']],
  'priceKopecks': price,
  'oldPriceKopecks': oldPrice,
  'unit': 'kilogram',
  'promotion': promotion,
  'packages': packages,
  'availability': {'inStock': inStock, 'storeAddress': _storeAddress, 'otherStoresCount': otherStores},
  'description': description,
  'composition': 'свинина',
  'cut': cut,
  'storage': [_chilled, _shelfLife21],
};

Json _vacuum(int grams, {String? image}) => {
  'id': 'vacuum',
  'title': 'Вакуумный пакет',
  'details': '≈ ${_kg(grams)}',
  'weightGrams': grams,
  if (image != null) 'imageUrl': _image(image),
};

Json _box(int grams, int packs, {String? image}) => {
  'id': 'box',
  'title': 'Гофрокороб',
  'details': '${_kg(grams)}, $packs ${packs < 5 ? 'пакета' : 'пакетов'}',
  'weightGrams': grams,
  if (image != null) 'imageUrl': _image(image),
};

String _kg(int grams) {
  final kg = grams / 1000;
  final text = kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toString();
  return '${text.replaceAll('.', ',')} кг';
}

final Map<String, Json> _products = {
  'goulash': {
    'id': 'goulash',
    'title': 'Гуляш из свинины',
    'breadcrumbs': ['Свинина', 'Полуфабрикаты'],
    'subcategoryIds': ['boneless'],
    'subtitle': 'Охлаждённый, упаковка 400 г',
    'packLabel': 'за 400 г',
    'imageUrls': [_image('product-gulyash.jpg'), _image('promo-steak.jpg')],
    'priceKopecks': 27900,
    'oldPriceKopecks': 34900,
    'unit': 'pack',
    'pricePerKgKopecks': 69800,
    'promotion': {'id': 'neck-week', 'title': 'Неделя шейки: −20% на стейки и гуляш', 'validUntil': '2026-12-25'},
    'packages': <Json>[],
    'availability': {'inStock': true, 'storeAddress': _storeAddress, 'otherStoresCount': 12},
    'description':
        'Кусочки свинины без кости для гуляша, рагу и тушения. Охлаждённое мясо с собственных ферм АГРОЭКО, '
        'упаковано в газовой среде и дольше остаётся свежим.',
    'composition': 'свинина',
    'nutrition': {'proteins': 13, 'fats': 32, 'carbohydrates': 0, 'kcal': 340},
    'storage': [
      _chilled,
      {'kind': 'afterOpening', 'text': 'После вскрытия упаковки — не более 48 часов в пределах срока годности'},
    ],
  },
  'shank': _weighted(
    id: 'shank',
    title: 'Голяшка свиная',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'product-golyashka.jpg',
    price: 32900,
    description:
        'Часть свиной туши, прилегающая к коленному суставу; голень или предплечье. Состоит главным образом '
        'из соединительных тканей и грубых мышц, покрыта толстым слоем жира. В задней голяшке содержится больше '
        'мяса, поэтому она идёт на вторые блюда. Переднюю чаще используют для супов и холодцов.',
    packages: [_vacuum(2500, image: 'golyashka-pack.jpg'), _box(15000, 6, image: 'golyashka-box.jpg')],
    otherStores: 8,
    cut: {'imageUrl': _image('golyashka-cut.png'), 'title': 'Часть туши', 'caption': 'Голень или предплечье'},
  ),
  'knuckle': _weighted(
    id: 'knuckle',
    title: 'Рулька свиная',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'cat-rulka.jpg',
    price: 29900,
    description:
        'Часть свиного окорока, которая плотно прилегает к коленному суставу, предплечью или голяшке. Состоит '
        'из грубых мышц и соединительных тканей. Задняя рулька более мясистая. Переднюю чаще используют '
        'для супов и холодцов.',
    packages: [_vacuum(2150), _box(16000, 7)],
    otherStores: 10,
  ),
  'loin-ribs': _weighted(
    id: 'loin-ribs',
    title: 'Рёбра свиные с корейки',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'cat-rebra-koreyka.jpg',
    price: 38900,
    oldPrice: 45900,
    promotion: {'id': 'grill-ribs', 'title': 'Рёбра для гриля: −15%', 'validUntil': '2026-12-31'},
    description:
        'Эта часть свиной туши располагается по обе стороны позвоночника. Такие рёбрышки высоко ценятся: '
        'по сравнению с другими мышцами пояснице не приходится много трудиться. Это нежное мясо, которое '
        'готовят целым куском или разрезают на доли.',
    packages: [_vacuum(900), _box(9000, 10)],
    otherStores: 6,
  ),
  'shoulder-ribs': _weighted(
    id: 'shoulder-ribs',
    title: 'Рёбра подлопаточные',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'cat-rebra-podlop.jpg',
    price: 39900,
    description:
        'Рёбра с первого по четвёртое с межрёберными, наружными и внутренними мышцами. Содержат много мяса '
        'с прожилками сала. В кулинарии используются для запекания, тушения, копчения и варки бульонов.',
    packages: [_vacuum(1000), _box(14000, 14)],
    otherStores: 9,
  ),
  'loin-on-bone': _weighted(
    id: 'loin-on-bone',
    title: 'Корейка свиная на кости',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'cat-koreyka.jpg',
    price: 49900,
    description:
        'Удлинённый филейный отруб правильной формы ровного розового цвета из спинной части туши. Содержит '
        'очень мало жира. Благодаря вкусовым и питательным свойствам относится к первому сорту мяса.',
    packages: [_vacuum(5000), _box(20000, 4)],
    otherStores: 5,
  ),
  'belly-on-bone': _weighted(
    id: 'belly-on-bone',
    title: 'Грудинка свиная на кости, на шкуре',
    subcategoryId: 'bone-in',
    subcategory: 'Мясо на кости',
    image: 'cat-grudinka.jpg',
    price: 42900,
    description:
        'Отруб первой категории с идеальным соотношением жира и мышечных волокон, располагается поверх рёбер '
        'туши. Плоской формы, на кости и на шкуре, мясо — полосками внутри сала.',
    packages: [_vacuum(6000), _box(18000, 3)],
    inStock: false,
    otherStores: 3,
  ),
};
