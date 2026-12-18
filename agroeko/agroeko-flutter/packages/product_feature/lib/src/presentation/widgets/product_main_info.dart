import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/product_models.dart';
import '../product_state.dart';

/// Название, цена, акция, упаковки и наличие.
class ProductMainInfo extends StatelessWidget {
  const ProductMainInfo({super.key, required this.state, required this.onEvent});

  final ProductReady state;
  final ValueChanged<ProductEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final details = state.details;
    final kilogramPrice = details.price.kilogramAmount;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details.breadcrumbs.join(' · '), style: AppText.caption13.copyWith(color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(details.title.toUpperCase(), style: AppText.productTitle),
          const SizedBox(height: 4),
          Text(details.subtitle, style: AppText.body15.copyWith(color: AppColors.muted)),
          const SizedBox(height: 18),
          _PriceRow(price: details.price),
          if (details.promotion case final promotion?) ...[
            const SizedBox(height: 18),
            _PromotionPlate(promotion: promotion, onTap: () => onEvent(const PromotionTapped())),
          ],
          if (details.packages.isNotEmpty && kilogramPrice != null) ...[
            const SizedBox(height: 18),
            Text('Упаковка', style: AppText.cardTitle),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, package) in details.packages.indexed) ...[
                    if (index > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _PackageCard(
                        package: package,
                        fallbackImage: details.imageUrls.first,
                        kilogramPrice: kilogramPrice,
                        selected: package.id == state.selectedPackageId,
                        onTap: () => onEvent(PackageSelected(package.id)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          _AvailabilityBlock(
            availability: details.availability,
            onOtherStores: () => onEvent(const OtherStoresTapped()),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.price});

  final Price price;

  @override
  Widget build(BuildContext context) {
    final muted17 = AppText.oldPrice.copyWith(color: AppColors.muted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(formatRub(price.amount), style: AppText.price.copyWith(color: AppColors.greenDeep)),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: switch ((price.isOnSale, price.unit)) {
            (true, _) => Text(
              formatRub(price.oldAmount!),
              style: muted17.copyWith(decoration: TextDecoration.lineThrough, decorationColor: AppColors.muted),
            ),
            (false, PriceUnit.kilogram) => Text('за 1 кг', style: muted17),
            (false, PriceUnit.pack) => const SizedBox.shrink(),
          },
        ),
        const Spacer(),
        if (price.unit == PriceUnit.pack && price.perKilogram != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${formatRub(price.perKilogram!)} за 1 кг',
              style: AppText.caption13.copyWith(color: AppColors.muted),
            ),
          ),
      ],
    );
  }
}

class _PromotionPlate extends StatelessWidget {
  const _PromotionPlate({required this.promotion, required this.onTap});

  final ProductPromotion promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(12)),
            child: const Icon(LucideIcons.badgePercent, size: 22, color: AppColors.greenDeep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(promotion.title, style: AppText.title15.copyWith(color: AppColors.surface)),
                const SizedBox(height: 2),
                Text(promotion.validityLabel, style: AppText.caption13.copyWith(color: AppColors.onGreenSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.lime),
        ],
      ),
    ),
  );
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.fallbackImage,
    required this.kilogramPrice,
    required this.selected,
    required this.onTap,
  });

  final PackageOption package;
  final String fallbackImage;
  final int kilogramPrice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    semanticLabel: '${package.title}, ${package.details}',
    child: Semantics(
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppColors.green : AppColors.line, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 84,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AppImage(package.imageUrl ?? fallbackImage, fit: BoxFit.contain),
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
                        child: const Icon(LucideIcons.check, size: 14, color: AppColors.surface),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(package.title, style: AppText.strong14),
                  const SizedBox(height: 2),
                  Text(package.details, style: AppText.caption12.copyWith(color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(
                    formatRub(package.approximateCost(kilogramPrice), approximate: true),
                    style: AppText.optionPrice.copyWith(color: selected ? AppColors.greenDeep : AppColors.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AvailabilityBlock extends StatelessWidget {
  const _AvailabilityBlock({required this.availability, required this.onOtherStores});

  final Availability availability;
  final VoidCallback onOtherStores;

  @override
  Widget build(BuildContext context) {
    final count = availability.otherStoresCount;
    final inStock = availability.inStock;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: inStock ? LucideIcons.circleCheck : LucideIcons.circleX,
            iconColor: inStock ? AppColors.success : AppColors.sale,
            title: inStock ? 'В наличии' : 'Нет в наличии',
            subtitle: availability.storeAddress,
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          Tappable(
            onTap: onOtherStores,
            child: _InfoRow(
              icon: LucideIcons.mapPin,
              iconColor: AppColors.green,
              title: 'Наличие в других магазинах',
              subtitle: count == 0
                  ? 'Нет в других магазинах'
                  : 'Есть в $count ${pluralRu(count, one: 'магазине', few: 'магазинах', many: 'магазинах')}',
              trailing: const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Icon(icon, size: 22, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.title15),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.caption13.copyWith(color: AppColors.muted)),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
