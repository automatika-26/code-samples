import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../domain/catalog_models.dart';

/// Карточка товара в сетке раздела.
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  static const height = 232.0;

  final ProductCard product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercent;
    return Tappable(
      onTap: onTap,
      semanticLabel: product.title,
      child: Opacity(
        opacity: product.inStock ? 1 : 0.55,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 122,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: AppImage(product.imageUrl, fit: BoxFit.contain),
                    ),
                    if (discount != null)
                      Positioned(
                        left: 0,
                        top: 12,
                        child: SalePlate(percent: discount, size: SalePlateSize.small),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            formatRub(product.price),
                            style: AppText.tilePrice.copyWith(
                              color: product.isOnSale ? AppColors.sale : AppColors.greenDeep,
                            ),
                          ),
                          if (product.oldPrice case final oldPrice? when product.isOnSale) ...[
                            const SizedBox(width: 6),
                            Text(
                              formatRub(oldPrice),
                              style: AppText.caption13.copyWith(
                                color: AppColors.muted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppColors.muted,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.productName),
                      const Spacer(),
                      Text(
                        product.inStock ? product.unitLabel : 'Нет в наличии',
                        style: product.inStock
                            ? AppText.caption12.copyWith(color: AppColors.muted)
                            : AppText.strong12,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
