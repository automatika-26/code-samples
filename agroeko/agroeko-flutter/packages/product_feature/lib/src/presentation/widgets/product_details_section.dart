import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/product_models.dart';

/// Описание, состав, схема разделки, пищевая ценность и хранение.
class ProductDetailsSection extends StatelessWidget {
  const ProductDetailsSection({super.key, required this.details});

  final ProductDetails details;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
    child: Column(
      children: [
        SurfaceCard(
          title: 'Описание',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(details.description, style: AppText.body14),
              if (details.cut case final cut?) _Separated(child: _CutRow(cut)),
              _Separated(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Состав:  ', style: AppText.strong14),
                      TextSpan(text: details.composition, style: AppText.label14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (details.nutrition case final nutrition?) ...[
          const SizedBox(height: 12),
          SurfaceCard(title: 'Пищевая ценность на 100 г', child: _NutritionTiles(nutrition)),
        ],
        if (details.storage.isNotEmpty) ...[
          const SizedBox(height: 12),
          SurfaceCard(
            title: 'Условия и срок хранения',
            child: Column(
              children: [
                for (final (index, note) in details.storage.indexed) ...[
                  if (index > 0) const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(_storageIcon(note.kind), size: 20, color: AppColors.green),
                      const SizedBox(width: 10),
                      Expanded(child: Text(note.text, style: AppText.body14)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.info, size: 16, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Цена и наличие указаны для выбранного магазина. Окончательную цену считает касса.',
                  style: AppText.note12.copyWith(color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  static IconData _storageIcon(StorageKind kind) => switch (kind) {
    StorageKind.temperature => LucideIcons.thermometerSnowflake,
    StorageKind.afterOpening => LucideIcons.packageOpen,
    StorageKind.shelfLife => LucideIcons.calendarClock,
  };
}

class _Separated extends StatelessWidget {
  const _Separated({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 10),
      const Divider(height: 1, thickness: 1, color: AppColors.line),
      const SizedBox(height: 10),
      child,
    ],
  );
}

class _CutRow extends StatelessWidget {
  const _CutRow(this.cut);

  final CutInfo cut;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 140, height: 70, child: AppImage(cut.imageUrl, fit: BoxFit.contain)),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(cut.title, style: AppText.strong14),
            const SizedBox(height: 4),
            Text(cut.caption, style: AppText.caption13.copyWith(color: AppColors.muted, height: 18 / 13)),
          ],
        ),
      ),
    ],
  );
}

class _NutritionTiles extends StatelessWidget {
  const _NutritionTiles(this.nutrition);

  final Nutrition nutrition;

  static String _grams(double value) {
    final text = value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
    return '${text.replaceAll('.', ',')}\u00A0г';
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, (value, label, accent)) in [
        (_grams(nutrition.proteins), 'белки', false),
        (_grams(nutrition.fats), 'жиры', false),
        (_grams(nutrition.carbohydrates), 'углеводы', false),
        ('${nutrition.kcal}', 'ккал', true),
      ].indexed) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: accent ? AppColors.green : AppColors.limeSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(value, style: AppText.sectionTitle.copyWith(color: accent ? AppColors.surface : AppColors.greenDeep)),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.caption12.copyWith(color: accent ? AppColors.onGreenSecondary : AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}
