import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';
import '../foundation/typography.dart';
import 'buttons.dart';

/// Пункт нижнего меню.
final class BrandTabItem {
  const BrandTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Нижнее меню: активный пункт — в светло-лаймовой «таблетке».
class BrandTabBar extends StatelessWidget {
  const BrandTabBar({super.key, required this.items, required this.currentIndex, required this.onSelect});

  final List<BrandTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: AppColors.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(6, 8, 6, bottom > 0 ? bottom - 8 : 8),
        child: Row(
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: Tappable(
                  onTap: () => onSelect(index),
                  semanticLabel: item.label,
                  child: _Tab(item: item, active: index == currentIndex),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active});

  final BrandTabItem item;
  final bool active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 52,
          height: 30,
          decoration: BoxDecoration(
            color: active ? AppColors.limeSoft : const Color(0x00EEF6DC),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(item.icon, size: 22, color: active ? AppColors.green : AppColors.muted),
        ),
        const SizedBox(height: 4),
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.visible,
          softWrap: false,
          style: (active ? AppText.tabActive : AppText.tab).copyWith(
            color: active ? AppColors.green : AppColors.muted,
          ),
        ),
      ],
    ),
  );
}
