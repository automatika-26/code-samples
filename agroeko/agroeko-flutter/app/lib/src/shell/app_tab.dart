import 'package:ui_kit/ui_kit.dart';

/// Пять разделов нижнего меню из ТЗ.
enum AppTab {
  home(BrandTabItem(icon: LucideIcons.house, label: 'Главная')),
  catalog(BrandTabItem(icon: LucideIcons.layoutGrid, label: 'Каталог')),
  promotions(BrandTabItem(icon: LucideIcons.badgePercent, label: 'Акции')),
  profile(BrandTabItem(icon: LucideIcons.userRound, label: 'Профиль')),
  feedback(BrandTabItem(icon: LucideIcons.messageCircle, label: 'Обратная связь'));

  const AppTab(this.item);
  final BrandTabItem item;
}
