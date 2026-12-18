import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/home_models.dart';

/// Бонусная карта: баланс, правила программы и QR-код для кассы.
class LoyaltyCardView extends StatelessWidget {
  const LoyaltyCardView({super.key, required this.card, required this.diagonalOrigin});

  final LoyaltyCard card;
  final Offset diagonalOrigin;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: () => _showQr(context),
    semanticLabel: 'Показать QR-код карты на кассе',
    child: Container(
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(22)),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: BrandDiagonal(
                color: const Color(0x14000000),
                origin: diagonalOrigin,
                screenWidth: MediaQuery.sizeOf(context).width,
              ),
            ),
          ),
          const Positioned(left: 150, top: 92, child: LogoMark(width: 150, height: 110, opacity: 0.16)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('МОИ БОНУСЫ', style: AppText.overline.copyWith(color: AppColors.greenDeep)),
                          Text(
                            formatThousands(card.bonusBalance),
                            style: AppText.balance.copyWith(color: AppColors.greenDeep),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _RuleChip('Начисляем ${card.accrualPercent}% от покупки'),
                          const SizedBox(height: 6),
                          _RuleChip('Оплата бонусами до ${card.maxPaymentPercent}%'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                      child: QrCodeView(data: card.cardNumber, size: 76),
                    ),
                    Row(
                      children: [
                        const Icon(LucideIcons.scanLine, size: 14, color: AppColors.greenDeep),
                        const SizedBox(width: 4),
                        Text('На кассе', style: AppText.strong12.copyWith(color: AppColors.greenDeep)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  void _showQr(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Покажите код на кассе', style: AppText.cardTitle),
            const SizedBox(height: 4),
            Text('Бонусы начислятся автоматически', style: AppText.caption13.copyWith(color: AppColors.muted)),
            const SizedBox(height: 20),
            QrCodeView(data: card.cardNumber, size: 220),
            const SizedBox(height: 16),
            Text(card.cardNumber, style: AppText.title15.copyWith(letterSpacing: 1.5)),
          ],
        ),
      ),
    ),
  );
}

class _RuleChip extends StatelessWidget {
  const _RuleChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: AppColors.chipOnLime, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: AppText.strong12.copyWith(color: AppColors.greenDeep)),
  );
}
