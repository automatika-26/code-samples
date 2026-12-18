import 'package:ui_kit/ui_kit.dart';

import 'demo_section.dart';

/// Разделы нижнего меню, которых нет в макете примера.
abstract final class DemoTabs {
  static const promotions = DemoSection(
    title: 'Акции',
    icon: LucideIcons.badgePercent,
    text: 'Список всех акций покажем в полной версии. В примере акции есть на главной и в каталоге.',
  );

  static const profile = DemoSection(
    title: 'Профиль',
    icon: LucideIcons.userRound,
    text: 'Вход по телефону, анкета и история покупок — в полной версии приложения.',
  );

  static const feedback = DemoSection(
    title: 'Обратная связь',
    icon: LucideIcons.messageCircle,
    text: 'Здесь покупатель оставит отзыв о магазине или товаре и получит ответ.',
  );
}
