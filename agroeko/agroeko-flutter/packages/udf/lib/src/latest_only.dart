/// Пропускает только ответ последнего запроса.
///
/// Если пользователь нажал «Повторить», пока шла прошлая загрузка,
/// устаревший ответ не перезапишет свежий.
final class LatestOnly {
  int _generation = 0;

  Future<void> run<T>(Future<T> Function() request, void Function(T result) onLatest) async {
    final generation = ++_generation;
    final result = await request();
    if (generation == _generation) onLatest(result);
  }
}
