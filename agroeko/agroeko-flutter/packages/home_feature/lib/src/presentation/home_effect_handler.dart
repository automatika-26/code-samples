import 'package:udf/udf.dart';

import '../domain/home_ports.dart';
import 'home_state.dart';

final class HomeEffectHandler implements EffectHandler<HomeEffect, HomeEvent> {
  HomeEffectHandler({required this._loader, required this._navigate});

  final HomeLoader _loader;
  final HomeNavigate _navigate;
  final _latest = LatestOnly();

  @override
  Future<void> handle(HomeEffect effect, Dispatch<HomeEvent> dispatch) async {
    switch (effect) {
      case LoadHome():
        await _latest.run<HomeEvent>(() async {
          try {
            return HomeLoaded(await _loader.load());
          } on HomeLoadException catch (error) {
            return HomeLoadFailed(error.message);
          }
        }, dispatch);
      case Navigate(:final destination):
        _navigate(destination);
    }
  }
}
