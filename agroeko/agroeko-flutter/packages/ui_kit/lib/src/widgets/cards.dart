import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../foundation/colors.dart';
import '../foundation/typography.dart';
import 'buttons.dart';

/// Белая карточка раздела с заголовком.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, this.title, required this.child, this.padding = const EdgeInsets.all(18)});

  final String? title;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[Text(title!, style: AppText.cardTitle), const SizedBox(height: 10)],
        child,
      ],
    ),
  );
}

/// Заголовок секции с ссылкой «Все».
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onShowAll});

  final String title;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: AppText.sectionTitle),
      if (onShowAll != null)
        Tappable(
          onTap: onShowAll,
          child: Row(
            children: [
              Text('Все', style: AppText.strong14.copyWith(color: AppColors.green)),
              const SizedBox(width: 2),
              const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.green),
            ],
          ),
        ),
    ],
  );
}
