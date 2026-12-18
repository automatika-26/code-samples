import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../foundation/colors.dart';
import '../foundation/typography.dart';

/// Нажимаемая область с лёгким затемнением под пальцем.
class Tappable extends StatefulWidget {
  const Tappable({super.key, required this.child, this.onTap, this.semanticLabel});

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: widget.onTap != null,
    label: widget.semanticLabel,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedOpacity(
        opacity: _pressed ? 0.6 : 1,
        duration: const Duration(milliseconds: 90),
        child: widget.child,
      ),
    ),
  );
}

/// Круглая полупрозрачная кнопка на зелёной шапке: «назад», поиск.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({super.key, required this.icon, required this.onTap, required this.semanticLabel});

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    semanticLabel: semanticLabel,
    child: Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(color: AppColors.glass, shape: BoxShape.circle),
      child: Icon(icon, size: 22, color: AppColors.surface),
    ),
  );
}

/// Колокольчик уведомлений со счётчиком непрочитанных.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key, required this.unreadCount, required this.onTap});

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    semanticLabel: 'Уведомления, непрочитанных: $unreadCount',
    child: SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(color: AppColors.glassLight, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(LucideIcons.bell, size: 22, color: AppColors.surface),
          ),
          if (unreadCount > 0)
            Positioned(
              left: 24,
              top: 2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18),
                height: 18,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(9)),
                alignment: Alignment.center,
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: AppText.tag11.copyWith(fontSize: 10, color: AppColors.greenDeep),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Основная кнопка: зелёная, во всю ширину.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Container(
      height: 54,
      decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: AppColors.lime), const SizedBox(width: 10)],
          Text(label, style: AppText.buttonLabel.copyWith(color: AppColors.surface)),
        ],
      ),
    ),
  );
}
