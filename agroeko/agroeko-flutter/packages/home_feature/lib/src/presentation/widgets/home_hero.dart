import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/home_models.dart';
import 'loyalty_card_view.dart';

/// Зелёная шапка: магазин, уведомления и бонусная карта.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.data, required this.onStorePicker, required this.onNotifications});

  static const headerHeight = 62.0;
  static const horizontalInset = 20.0;

  final HomeData data;
  final VoidCallback onStorePicker;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return BrandHero(
      child: Padding(
        padding: EdgeInsets.only(top: top, bottom: 24),
        child: Column(
          children: [
            SizedBox(
              height: headerHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(horizontalInset, 2, horizontalInset, 18),
                child: Row(
                  children: [
                    const LogoMark(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Tappable(
                        onTap: onStorePicker,
                        semanticLabel: 'Выбрать магазин',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Ближайший магазин', style: AppText.caption12.copyWith(color: AppColors.onGreenMuted)),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    data.nearestStoreAddress,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.buttonLabel.copyWith(color: AppColors.surface),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.lime),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    NotificationBellButton(unreadCount: data.unreadNotifications, onTap: onNotifications),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: horizontalInset),
              child: LoyaltyCardView(
                card: data.card,
                // Полоса на карте продолжает диагональ фона шапки.
                diagonalOrigin: Offset(horizontalInset, top + headerHeight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
