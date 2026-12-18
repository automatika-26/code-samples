import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'typography.dart';

/// Тема Material, согласованная с макетом: фон, акцент, шрифт интерфейса.
ThemeData buildAgroecoTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    secondary: AppColors.lime,
    surface: AppColors.surface,
    error: AppColors.sale,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    // Шрифт объявлен в пакете ui_kit, поэтому имя семейства — с префиксом пакета.
    fontFamily: 'packages/ui_kit/Golos Text',
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: AppText.label14.copyWith(color: AppColors.surface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green),
  );
}
