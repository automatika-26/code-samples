import 'home_destination.dart';
import 'home_models.dart';

/// Источник данных главной. Бросает только [HomeLoadException].
abstract interface class HomeLoader {
  Future<HomeData> load();
}

final class HomeLoadException implements Exception {
  const HomeLoadException(this.message);

  final String message;
}

/// Переход с главной. Куда именно и как — решает приложение.
typedef HomeNavigate = void Function(HomeDestination destination);
