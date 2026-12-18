import 'package:flutter/widgets.dart';

import 'colors.dart';

/// Текстовые стили макета.
///
/// `display` — Roboto Condensed для заголовков и цен,
/// остальные — Golos Text для интерфейса.
abstract final class AppText {
  static const _ui = 'Golos Text';
  static const _display = 'Roboto Condensed';
  static const _package = 'ui_kit';

  static TextStyle _d(double size, {double? height, double spacing = 0}) => TextStyle(
    fontFamily: _display,
    package: _package,
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: height == null ? null : height / size,
    letterSpacing: spacing,
    color: AppColors.ink,
  );

  static TextStyle _u(double size, FontWeight weight, {double? height}) => TextStyle(
    fontFamily: _ui,
    package: _package,
    fontSize: size,
    fontWeight: weight,
    height: height == null ? null : height / size,
    color: AppColors.ink,
  );

  static final balance = _d(64, height: 67, spacing: -1);
  static final price = _d(42, height: 42);
  static final productTitle = _d(30, height: 33);
  static final screenTitle = _d(30);
  static final bannerTitle = _d(24, height: 24);
  static final headerTitle = _d(24);
  static final sectionTitle = _d(22);
  static final tilePrice = _d(22);
  static final tileLabel = _d(21);
  static final cardTitle = _d(19);
  static final optionPrice = _d(18);
  static final plateSmall = _d(16);
  static final overline = _d(14, spacing: 1.2);

  static final oldPrice = _u(17, FontWeight.w400);
  static final buttonLabel = _u(16, FontWeight.w600);
  static final title15 = _u(15, FontWeight.w600);
  static final body15 = _u(15, FontWeight.w400);
  static final body14 = _u(14, FontWeight.w400, height: 20);
  static final label14 = _u(14, FontWeight.w400);
  static final medium14 = _u(14, FontWeight.w500);
  static final strong14 = _u(14, FontWeight.w600);
  static final productName = _u(14, FontWeight.w500, height: 19);
  static final caption13 = _u(13, FontWeight.w400);
  static final medium13 = _u(13, FontWeight.w500);
  static final caption12 = _u(12, FontWeight.w400);
  static final note12 = _u(12, FontWeight.w400, height: 17);
  static final strong12 = _u(12, FontWeight.w600);
  static final tag11 = _u(11, FontWeight.w700);
  static final tab = _u(10, FontWeight.w500);
  static final tabActive = _u(10, FontWeight.w700);
}
