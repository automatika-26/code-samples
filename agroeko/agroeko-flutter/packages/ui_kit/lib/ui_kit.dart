/// Фирменный стиль АГРОЭКО: токены, тема и общие виджеты.
///
/// Цвета и шрифты взяты из макета `design/agroeco-app.pen`.
/// Иконки — набор Lucide, тот же, что в макете.
library;

export 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

export 'src/foundation/colors.dart' show AppColors;
export 'src/foundation/format.dart' show formatRub, formatThousands, pluralRu;
export 'src/foundation/theme.dart' show buildAgroecoTheme;
export 'src/foundation/typography.dart' show AppText;
export 'src/widgets/app_image.dart' show AppImage, ImageResolver, ImageResolverScope;
export 'src/widgets/brand_hero.dart' show BrandDiagonal, BrandHero;
export 'src/widgets/buttons.dart' show GlassIconButton, NotificationBellButton, PrimaryButton, Tappable;
export 'src/widgets/cards.dart' show SectionHeader, SurfaceCard;
export 'src/widgets/logo_mark.dart' show LogoMark;
export 'src/widgets/page_dots.dart' show PageDots;
export 'src/widgets/qr_code_view.dart' show QrCodeView;
export 'src/widgets/sale_plate.dart' show SalePlate, SalePlateSize;
export 'src/widgets/screen_states.dart' show ErrorView, LoadingView;
export 'src/widgets/status_bar_scrim.dart' show StatusBarScrim;
export 'src/widgets/tab_bar.dart' show BrandTabBar, BrandTabItem;
