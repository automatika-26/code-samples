/// Исполняет эффекты, которые запросил `Reducer`, и сообщает о результате
/// новыми событиями. Здесь живут сеть, хранилища и навигация — всё, что
/// приходит через зависимости, переданные в инициализатор.
public protocol EffectHandler<Effect, Event>: Sendable {
    associatedtype Effect
    associatedtype Event

    func handle(_ effect: Effect) -> AsyncStream<Event>
}

public extension AsyncStream {
    /// Поток из одной асинхронной операции. Отмена потока отменяет операцию.
    static func single(_ operation: @escaping @Sendable () async -> Element?) -> AsyncStream<Element>
    where Element: Sendable {
        AsyncStream { continuation in
            let task = Task {
                if let element = await operation(), !Task.isCancelled {
                    continuation.yield(element)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    /// Эффект без ответного события: например, навигация.
    static func fireAndForget(_ operation: @escaping @Sendable () async -> Void) -> AsyncStream<Element>
    where Element: Sendable {
        single {
            await operation()
            return nil
        }
    }
}
