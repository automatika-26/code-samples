import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Переключатель-«таблетка»: подраздел или фильтр.
class FilterPill extends StatelessWidget {
  const FilterPill({super.key, required this.label, required this.selected, required this.onTap, this.compact = false});

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = compact ? AppText.medium13 : AppText.medium14;
    return Tappable(
      onTap: onTap,
      child: Semantics(
        selected: selected,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: compact
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.green : AppColors.surface,
            borderRadius: BorderRadius.circular(compact ? 10 : 20),
          ),
          child: Text(
            label,
            style: selected
                ? base.copyWith(color: AppColors.surface, fontWeight: FontWeight.w600)
                : base,
          ),
        ),
      ),
    );
  }
}
