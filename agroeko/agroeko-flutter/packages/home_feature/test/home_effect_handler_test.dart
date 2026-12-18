import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:home_feature/home_feature.dart';
import 'package:home_feature/src/presentation/home_effect_handler.dart';
import 'package:home_feature/src/presentation/home_state.dart';

import 'fixtures.dart';

void main() {
  test('успешная загрузка сообщает HomeLoaded', () async {
    final sut = makeSut();
    final events = <HomeEvent>[];

    final done = sut.handler.handle(const LoadHome(), events.add);
    sut.loader.reply(homeData);
    await done;

    expect(events.single, isA<HomeLoaded>().having((e) => e.data, 'data', same(homeData)));
  });

  test('ошибка загрузки становится событием HomeLoadFailed', () async {
    final sut = makeSut();
    final events = <HomeEvent>[];

    final done = sut.handler.handle(const LoadHome(), events.add);
    sut.loader.fail(const HomeLoadException('Сервер недоступен'));
    await done;

    expect(events.single, isA<HomeLoadFailed>().having((e) => e.message, 'message', 'Сервер недоступен'));
  });

  test('ответ устаревшей загрузки отбрасывается', () async {
    final sut = makeSut();
    final events = <HomeEvent>[];

    final first = sut.handler.handle(const LoadHome(), events.add);
    final second = sut.handler.handle(const LoadHome(), events.add);
    sut.loader.reply(homeData, index: 0);
    sut.loader.reply(homeData, index: 1);
    await Future.wait([first, second]);

    expect(events, hasLength(1));
  });

  test('переход передаётся приложению', () async {
    final sut = makeSut();

    await sut.handler.handle(const Navigate(ToFeedback()), (_) {});

    expect(sut.destinations.single, isA<ToFeedback>());
  });
}

({HomeEffectHandler handler, ControlledLoader loader, List<HomeDestination> destinations}) makeSut() {
  final loader = ControlledLoader();
  final destinations = <HomeDestination>[];
  final handler = HomeEffectHandler(loader: loader, navigate: destinations.add);
  return (handler: handler, loader: loader, destinations: destinations);
}

/// Загрузчик, ответ которого тест выдаёт вручную.
final class ControlledLoader implements HomeLoader {
  final _requests = <Completer<HomeData>>[];

  void reply(HomeData data, {int index = 0}) => _requests[index].complete(data);

  void fail(HomeLoadException error) => _requests.single.completeError(error);

  @override
  Future<HomeData> load() {
    final request = Completer<HomeData>();
    _requests.add(request);
    return request.future;
  }
}
