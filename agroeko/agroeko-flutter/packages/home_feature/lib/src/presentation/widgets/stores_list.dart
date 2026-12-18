import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/home_models.dart';

/// Магазины рядом: адрес, часы работы, расстояние.
class StoresList extends StatelessWidget {
  const StoresList({super.key, required this.stores, required this.onTap});

  final List<NearbyStore> stores;
  final ValueChanged<NearbyStore> onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
    child: Column(
      children: [
        for (final (index, store) in stores.indexed) ...[
          if (index > 0) const Divider(height: 1, thickness: 1, color: AppColors.line),
          Tappable(onTap: () => onTap(store), child: _StoreRow(store)),
        ],
      ],
    ),
  );
}

class _StoreRow extends StatelessWidget {
  const _StoreRow(this.store);

  final NearbyStore store;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: AppColors.limeSoft, borderRadius: BorderRadius.circular(12)),
          child: const Icon(LucideIcons.store, size: 22, color: AppColors.green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(store.address, style: AppText.title15),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: store.isOpen ? AppColors.lime : AppColors.muted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(store.openingHours, style: AppText.caption13.copyWith(color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const Icon(LucideIcons.navigation, size: 14, color: AppColors.green),
        const SizedBox(width: 4),
        Text(store.distanceLabel, style: AppText.strong14.copyWith(color: AppColors.green)),
      ],
    ),
  );
}
