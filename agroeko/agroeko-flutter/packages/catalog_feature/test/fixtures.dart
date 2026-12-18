import 'package:catalog_feature/catalog_feature.dart';

ProductCard product(
  String id, {
  int price = 10000,
  int? oldPrice,
  bool inStock = true,
  Set<String> subcategories = const {'bone-in'},
}) => ProductCard(
  id: id,
  title: id,
  imageUrl: 'missing.jpg',
  price: price,
  oldPrice: oldPrice,
  unit: PriceUnit.kilogram,
  inStock: inStock,
  subcategoryIds: subcategories,
);

final knuckle = product('knuckle', price: 29900);
final shank = product('shank', price: 32900);
final loinRibs = product('loin-ribs', price: 38900, oldPrice: 45900);
final belly = product('belly', price: 42900, inStock: false);
final goulash = product('goulash', price: 27900, oldPrice: 34900, subcategories: {'boneless'});

final pork = CategoryListing(
  id: 'pork',
  title: 'Свинина',
  subcategories: const [
    Subcategory(id: 'bone-in', title: 'Мясо на кости'),
    Subcategory(id: 'boneless', title: 'Без кости'),
    Subcategory(id: 'mince', title: 'Фарш'),
  ],
  products: [belly, shank, goulash, loinRibs, knuckle],
);
