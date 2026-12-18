import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';

/// Превращает адрес картинки из API в [ImageProvider].
typedef ImageResolver = ImageProvider Function(String url);

/// Задаёт, как [AppImage] получает картинки. Схему адресов знает только
/// composition root: настоящий сервер отдаёт `https://`, демо — свои адреса.
/// Без области видимости картинки грузятся из сети.
class ImageResolverScope extends InheritedWidget {
  const ImageResolverScope({super.key, required this.resolve, required super.child});

  final ImageResolver resolve;

  static ImageResolver of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ImageResolverScope>()?.resolve ?? NetworkImage.new;

  @override
  bool updateShouldNotify(ImageResolverScope oldWidget) => oldWidget.resolve != resolve;
}

/// Картинка по адресу из API; при ошибке — нейтральная подложка.
class AppImage extends StatelessWidget {
  const AppImage(this.url, {super.key, this.fit = BoxFit.cover, this.alignment = Alignment.center});

  final String url;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image(
    image: ImageResolverScope.of(context)(url),
    fit: fit,
    alignment: alignment,
    errorBuilder: (context, error, stackTrace) => const ColoredBox(color: AppColors.limeSoft),
  );
}
