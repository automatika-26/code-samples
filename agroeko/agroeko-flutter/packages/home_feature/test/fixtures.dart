import 'package:home_feature/home_feature.dart';

const card = LoyaltyCard(cardNumber: '2900 0012', bonusBalance: 1250, accrualPercent: 5, maxPaymentPercent: 30);

const productPromo = Promotion(
  id: 'neck-week',
  title: 'Неделя шейки',
  subtitle: '−20% на стейки',
  badge: 'до 25.12.2026',
  imageUrl: 'missing.jpg',
  productId: 'goulash',
);

const generalPromo = Promotion(
  id: 'double-bonus',
  title: 'Бонусы ×2',
  subtitle: 'По выходным',
  badge: 'каждые выходные',
  imageUrl: 'missing.jpg',
);

const nearStore = NearbyStore(
  id: 'plekhanovskaya-22',
  address: 'ул. Плехановская, 22',
  openingHours: 'Ежедневно 08:00–22:00',
  isOpen: true,
  distanceMeters: 350,
);

const homeData = HomeData(
  card: card,
  nearestStoreAddress: 'ул. Плехановская, 22',
  unreadNotifications: 3,
  promotions: [productPromo, generalPromo],
  stores: [nearStore],
);
