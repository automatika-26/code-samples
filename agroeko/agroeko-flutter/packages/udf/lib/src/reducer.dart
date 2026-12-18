/// Отправка события в Store.
typedef Dispatch<Event> = void Function(Event event);

/// Чистая функция: следующее состояние и, при необходимости, эффект.
/// Без async и ввода-вывода.
abstract interface class Reducer<State, Event, Effect> {
  (State, Effect?) reduce(State state, Event event);
}

/// Выполняет эффект и сообщает результат событиями через [dispatch].
/// Доменные ошибки становятся событиями; всё остальное — ошибка программы.
abstract interface class EffectHandler<Effect, Event> {
  Future<void> handle(Effect effect, Dispatch<Event> dispatch);
}
