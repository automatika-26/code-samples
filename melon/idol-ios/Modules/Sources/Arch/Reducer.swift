/// Чистая функция перехода: получает событие, меняет состояние и,
/// если нужна работа с внешним миром, возвращает описание эффекта.
///
/// Reducer не выполняет побочных действий сам — поэтому вся логика экрана
/// проверяется синхронными тестами без моков и ожиданий.
public protocol Reducer<State, Event, Effect>: Sendable {
    associatedtype State
    associatedtype Event
    associatedtype Effect

    func reduce(_ state: inout State, _ event: Event) -> Effect?
}
