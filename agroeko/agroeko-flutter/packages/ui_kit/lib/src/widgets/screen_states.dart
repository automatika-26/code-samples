import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;

import '../foundation/colors.dart';
import '../foundation/typography.dart';
import 'buttons.dart';

/// Загрузка данных экрана.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
  );
}

/// Ошибка загрузки с повтором.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.refreshCw, size: 32, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: AppText.body15.copyWith(color: AppColors.muted)),
          const SizedBox(height: 20),
          SizedBox(width: 200, child: PrimaryButton(label: 'Повторить', onTap: onRetry)),
        ],
      ),
    ),
  );
}
